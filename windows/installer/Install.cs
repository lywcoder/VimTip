using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.IO.Compression;
using System.Reflection;
using System.Runtime.InteropServices;
using Microsoft.Win32;

namespace VimTipSetup {
public class Registration {
    internal const string KeyPath = @"Software\Microsoft\Windows\CurrentVersion\Uninstall\VimTip";
    public virtual Dictionary<string,object> Read() {
        using(var k=Registry.CurrentUser.OpenSubKey(KeyPath)) {
            if(k==null)return null;
            var values=new Dictionary<string,object>();
            foreach(string name in k.GetValueNames())values[name]=k.GetValue(name);
            return values;
        }
    }
    public virtual void Write(Dictionary<string,object> values) {
        using(var k=Registry.CurrentUser.CreateSubKey(KeyPath)) {
            foreach(string n in k.GetValueNames())if(!values.ContainsKey(n))k.DeleteValue(n);
            foreach(var pair in values)k.SetValue(pair.Key,pair.Value);
        }
    }
    public virtual void Delete() { Registry.CurrentUser.DeleteSubKeyTree(KeyPath,false); }
}

internal sealed class Layout {
    internal readonly string Home, Menu, Desktop, Startup, Config;
    internal readonly Registration Record;
    internal const string RegPath = @"Software\Microsoft\Windows\CurrentVersion\Uninstall\VimTip";
    internal string App { get { return Path.Combine(Home, "VimTip.exe"); } }
    internal string Remove { get { return Path.Combine(Home, "Uninstall.exe"); } }
    internal string Logon { get { return Path.Combine(Startup, "VimTip.lnk"); } }
    internal string Backup { get { return Path.Combine(Config, "previous-startup.lnk"); } }
    internal string Stamp { get { return Path.Combine(Config, "previous-startup-name.txt"); } }
    internal Layout(string home,string menu,string desktop,string startup,string config,Registration record) {
        Home=home; Menu=menu; Desktop=desktop; Startup=startup; Config=config; Record=record;
    }
    internal static Layout Standard() {
        return new Layout(Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),@"Programs\VimTip"),
            Environment.GetFolderPath(Environment.SpecialFolder.Programs),Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory),
            Environment.GetFolderPath(Environment.SpecialFolder.Startup),Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData),"VimTip"),new Registration());
    }
}
internal sealed class FileJournal : IDisposable {
    private readonly Dictionary<string,byte[]> before = new Dictionary<string,byte[]>(StringComparer.OrdinalIgnoreCase);
    private readonly List<string> dirs = new List<string>();
    private bool complete;
    private void Capture(string path) {
        if(!before.ContainsKey(path)) before.Add(path, File.Exists(path) ? File.ReadAllBytes(path) : null);
        string parent=Path.GetDirectoryName(path);
        if(!Directory.Exists(parent)) { Directory.CreateDirectory(parent); dirs.Add(parent); }
    }
    internal void Put(string path,byte[] bytes) {
        Capture(path);
        string tmp=Path.Combine(Path.GetDirectoryName(path),".vimtip-"+Guid.NewGuid().ToString("N")+".tmp");
        try { File.WriteAllBytes(tmp,bytes); if(File.Exists(path)) File.Replace(tmp,path,null); else File.Move(tmp,path); }
        finally { if(File.Exists(tmp)) File.Delete(tmp); }
    }
    internal void Delete(string path) { if(File.Exists(path)) { Capture(path); File.Delete(path); } }
    internal void Commit() { complete=true; }
    public void Dispose() {
        if(complete)return;
        foreach(var item in before) {
            if(item.Value==null) { if(File.Exists(item.Key))File.Delete(item.Key); }
            else File.WriteAllBytes(item.Key,item.Value);
        }
        for(int i=dirs.Count-1;i>=0;i--) if(Directory.Exists(dirs[i]) && Directory.GetFileSystemEntries(dirs[i]).Length==0)Directory.Delete(dirs[i]);
    }
}
internal static class Links {
    internal const string Mark="VimTip Logon v1";
    private static T With<T>(string path,Func<dynamic,T> action) {
        object shell=Activator.CreateInstance(Type.GetTypeFromProgID("WScript.Shell"));
        object shortcut=null;
        try { shortcut=((dynamic)shell).CreateShortcut(path); return action(shortcut); }
        finally { if(shortcut!=null)Marshal.FinalReleaseComObject(shortcut); Marshal.FinalReleaseComObject(shell); }
    }
    internal static string Target(string path) { return With<string>(path,s=>(string)s.TargetPath); }
    internal static string Icon(string path) { return With<string>(path,s=>(string)s.IconLocation); }
    internal static bool OwnedLogon(string path) { return File.Exists(path) && With<bool>(path,s=>(string)s.Description==Mark); }
    internal static bool ForApp(string path,string app) { return File.Exists(path) && String.Equals(Target(path),app,StringComparison.OrdinalIgnoreCase); }
    internal static byte[] Build(string app,bool logon) {
        string path=Path.Combine(Path.GetTempPath(),Guid.NewGuid().ToString("N")+".lnk");
        try {
            With<bool>(path,s=>{s.TargetPath=app; s.WorkingDirectory=Path.GetDirectoryName(app); s.Arguments=logon?"--tray":"";
                s.IconLocation=app+",0"; s.Description=logon?Mark:"VimTip"; s.Save(); return true;});
            return File.ReadAllBytes(path);
        } finally { if(File.Exists(path))File.Delete(path); }
    }
}
internal static class Engine {
    internal static bool Installed(Layout p) { return p.Record.Read()!=null; }
    internal static string DesktopLink(Layout p) { return Path.Combine(p.Desktop,"VimTip.lnk"); }
    private static string MenuLink(Layout p) { return Path.Combine(p.Menu,"VimTip.lnk"); }
    private static byte[] Payload(string id) {
        using(var packed=Assembly.GetExecutingAssembly().GetManifestResourceStream(id))
        using(var gz=new GZipStream(packed,CompressionMode.Decompress))
        using(var bytes=new MemoryStream()) { gz.CopyTo(bytes);return bytes.ToArray(); }
    }
    private static void SetLink(FileJournal j,string link,string app,bool enabled) {
        if(File.Exists(link) && !Links.ForApp(link,app)) {
            if(enabled)throw new IOException("已有其他快捷方式占用 "+link);
            return;
        }
        if(enabled)j.Put(link,Links.Build(app,false)); else j.Delete(link);
    }
    private static void Register(Layout p) {
        var old=p.Record.Read();
        var values=old==null?new Dictionary<string,object>():new Dictionary<string,object>(old);
        values["DisplayName"]="VimTip";values["DisplayVersion"]="1.2.0";values["DisplayIcon"]=p.App+",0";
        values["InstallLocation"]=p.Home;values["UninstallString"]="\""+p.Remove+"\" --uninstall";
        values["NoModify"]=1;values["NoRepair"]=1;
        try {p.Record.Write(values);}
        catch { if(old==null)p.Record.Delete();else p.Record.Write(old);throw; }
    }
    private static void CheckLocation(Layout p) {
        var record=p.Record.Read();
        if(record!=null && (!record.ContainsKey("InstallLocation") || !String.Equals(record["InstallLocation"] as string,p.Home,StringComparison.OrdinalIgnoreCase)))
            throw new IOException("同名安装记录指向其他目录，请先检查已安装的应用。");
    }
    internal static void Install(Layout p,bool desktop) {
        CheckLocation(p);
        if(File.Exists(p.App) && FileVersionInfo.GetVersionInfo(p.App).ProductName!="VimTip")
            throw new IOException("安装目录已有其他程序使用 VimTip.exe 文件名。");
        if(!Installed(p) && File.Exists(p.Remove))
            throw new IOException("安装目录已有卸载程序，请先检查。");
        using(var j=new FileJournal()) {
            j.Put(p.App,Payload("app.gz")); j.Put(p.Remove,Payload("remove.gz"));
            j.Put(Path.Combine(p.Home,"AutoHotkey-LICENSE.txt"),Payload("license.gz"));
            SetLink(j,MenuLink(p),p.App,true); SetLink(j,DesktopLink(p),p.App,desktop);
            if(Links.OwnedLogon(p.Logon))j.Put(p.Logon,Links.Build(p.App,true));
            Register(p); j.Commit();
        }
    }
    internal static bool CanRestore(Layout p) { return File.Exists(p.Backup) && File.Exists(p.Stamp); }
    internal static void Uninstall(Layout p,bool restore) {
        if(!Installed(p))throw new IOException("未找到 VimTip 安装记录。");
        CheckLocation(p);
        using(var j=new FileJournal()) {
            SetLink(j,MenuLink(p),p.App,false); SetLink(j,DesktopLink(p),p.App,false);
            if(Links.OwnedLogon(p.Logon) && Links.ForApp(p.Logon,p.App))j.Delete(p.Logon);
            if(restore && CanRestore(p)) {
                string n=File.ReadAllText(p.Stamp).Trim();
                if(n.Length<5 || n.IndexOfAny(Path.GetInvalidFileNameChars())>=0 || Path.GetFileName(n)!=n || !n.EndsWith(".lnk",StringComparison.OrdinalIgnoreCase))
                    throw new IOException("备份的快捷方式名称无效。");
                string dest=Path.Combine(p.Startup,n);
                if(File.Exists(dest))throw new IOException("启动文件夹里已有同名项目，旧备份已保留。");
                j.Put(dest,File.ReadAllBytes(p.Backup)); j.Delete(p.Backup); j.Delete(p.Stamp);
            }
            j.Delete(p.App); j.Delete(p.Remove); j.Delete(Path.Combine(p.Home,"AutoHotkey-LICENSE.txt"));
            p.Record.Delete(); j.Commit();
        }
        if(Directory.Exists(p.Home) && Directory.GetFileSystemEntries(p.Home).Length==0)Directory.Delete(p.Home);
    }
}
}

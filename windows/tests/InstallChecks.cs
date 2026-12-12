using System;
using System.IO;
using System.Linq;
using System.Diagnostics;
using System.Reflection;
using System.Runtime.InteropServices;
using Microsoft.Win32;
using Microsoft.Win32.SafeHandles;
using System.Windows.Forms;

class TestRegistration : VimTipSetup.Registration {
    System.Collections.Generic.Dictionary<string,object> data;
    public override System.Collections.Generic.Dictionary<string,object> Read(){return data;}
    public override void Write(System.Collections.Generic.Dictionary<string,object> values){data=values;}
    public override void Delete(){data=null;}
}
class InstallChecks {
    static Type layout, engine, links;
    static BindingFlags flags=BindingFlags.Static|BindingFlags.Instance|BindingFlags.NonPublic|BindingFlags.Public;
    static object Call(Type t,string method,params object[] args){return t.GetMethod(method,flags).Invoke(null,args);}
    static void Check(bool ok,string msg){if(!ok)throw new Exception(msg);Console.WriteLine("PASS "+msg);}
    static void NativeCheck(int error){if(error!=0)throw new System.ComponentModel.Win32Exception(error);}
    [STAThread] static int Main(string[] a) {
        try { Run(a);return 0; }
        catch(Exception err){while(err!=null){Console.WriteLine(err.GetType().Name+" "+err.Message+" "+err.StackTrace);err=err.InnerException;}return 1;}
    }
    static void Run(string[] a) {
        var setup=Assembly.LoadFile(Path.GetFullPath(a[0]));
        layout=setup.GetType("VimTipSetup.Layout");engine=setup.GetType("VimTipSetup.Engine");links=setup.GetType("VimTipSetup.Links");
        string root=Path.GetFullPath(a[1]);Directory.CreateDirectory(root);
        var registry=new TestRegistration();
        {
            string[] d={"Apps","Menu","Desktop","Startup","Config"};d=d.Select(x=>Directory.CreateDirectory(Path.Combine(root,x)).FullName).ToArray();
            var p=Activator.CreateInstance(layout,flags,null,new object[]{d[0],d[1],d[2],d[3],d[4],registry},null);
            var wizard=setup.GetType("VimTipSetup.Wizard");
            using(var window=(Form)Activator.CreateInstance(wizard,flags,null,new object[]{p,false},null)){
                Check(window.Controls.OfType<CheckBox>().Any(c=>c.Text.Contains("桌面"))&&window.Icon!=null,"setup wizard choices and icon");
            }
            string app=Path.Combine(d[0],"VimTip.exe"),un=Path.Combine(d[0],"Uninstall.exe");
            string desk=Path.Combine(d[2],"VimTip.lnk"),menu=Path.Combine(d[1],"VimTip.lnk"),startup=Path.Combine(d[3],"VimTip.lnk");
            string ini=Path.Combine(d[4],"settings.ini"),backup=Path.Combine(d[4],"previous-startup.lnk"),stamp=Path.Combine(d[4],"previous-startup-name.txt");
            string old=Path.Combine(root,"portable","VimTip.exe"),legacy=Path.Combine(d[3],"config.ahk.lnk");
            Func<string,bool,byte[]> link=(path,logon)=>(byte[])Call(links,"Build",path,logon);
            Func<string,string> dest=path=>(string)Call(links,"Target",path);
            File.WriteAllText(ini,"[Options]\r\nTapMs=217"); File.WriteAllBytes(legacy,link(Path.Combine(root,"config.ahk"),false));
            Call(engine,"Install",p,false);
            Check(File.Exists(app)&&File.Exists(un)&&!File.Exists(desk)&&!File.Exists(startup)&&File.Exists(legacy),"fresh install with legacy startup and desktop disabled");
            Check((string)registry.Read()["DisplayVersion"]=="1.2.0" && ((string)registry.Read()["UninstallString"]).Contains(un),"uninstall record values (isolated registry adapter)");
            File.Copy(legacy,backup);File.WriteAllText(stamp,"config.ahk.lnk");File.Delete(legacy);
            File.WriteAllBytes(startup,link(old,true));
            Call(engine,"Install",p,true);
            Check(dest(startup)==app&&dest(menu)==app&&dest(desk)==app,"upgrade migrates portable autostart and shortcut targets");
            Check(((string)Call(links,"Icon",menu)).Contains(app)&&((string)Call(links,"Icon",desk)).Contains(app),"start and desktop shortcuts use executable icon");
            Check(File.ReadAllText(ini).Contains("217")&&FileVersionInfo.GetVersionInfo(app).ProductVersion=="1.2.0","existing settings and version");
            string foreign=Path.Combine(root,"foreign.exe");
            File.WriteAllBytes(menu,link(foreign,false));bool failed=false;
            try{Call(engine,"Install",p,true);}catch(TargetInvocationException){failed=true;}
            Check(failed&&dest(menu)==foreign&&File.Exists(app)&&dest(startup)==app,"foreign link collision and transaction rollback");
            File.WriteAllBytes(menu,link(app,false));
            Call(engine,"Uninstall",p,true);
            Check(!File.Exists(app)&&!File.Exists(un)&&!File.Exists(menu)&&!File.Exists(desk)&&!File.Exists(startup)&&File.Exists(legacy)&&File.Exists(ini),"uninstall restores script and preserves settings");
            Check(!((bool)Call(engine,"Installed",p)),"uninstall removes product registration");
            File.WriteAllBytes(startup,link(foreign,false));
            Call(engine,"Install",p,false);Call(engine,"Uninstall",p,false);
            Check(dest(startup)==foreign,"unrelated startup preserved across reinstall and uninstall");
        }
    }
}

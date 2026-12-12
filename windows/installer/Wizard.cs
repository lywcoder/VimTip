using System;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;
using System.Windows.Forms;
[assembly: AssemblyTitle("VimTip 安装程序")]
[assembly: AssemblyProduct("VimTip Setup")]
[assembly: AssemblyVersion("1.2.0.0")]
[assembly: AssemblyFileVersion("1.2.0.0")]

namespace VimTipSetup {
internal static class Running {
    internal delegate bool Walk(IntPtr hwnd, IntPtr token);
    [DllImport("user32.dll")] static extern bool EnumWindows(Walk cb,IntPtr unused);
    [DllImport("user32.dll",CharSet=CharSet.Unicode)] static extern int GetClassName(IntPtr h,StringBuilder s,int count);
    [DllImport("user32.dll",CharSet=CharSet.Unicode)] static extern int GetWindowText(IntPtr h,StringBuilder s,int count);
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h,out int pid);
    [DllImport("user32.dll",SetLastError=true)] static extern bool PostMessage(IntPtr h,uint msg,IntPtr w,IntPtr l);
    internal static bool CloseApps(IWin32Window owner) {
        var found=new System.Collections.Generic.Dictionary<int,IntPtr>();
        EnumWindows(delegate(IntPtr h,IntPtr _) {
            var s=new StringBuilder(2048);GetClassName(h,s,s.Capacity);
            if(s.ToString()!="AutoHotkey")return true;
            int id;GetWindowThreadProcessId(h,out id);
            try { using(var p=Process.GetProcessById(id)) {
                var file=p.MainModule.FileName;
                var name=Path.GetFileName(file);
                bool knownApp=String.Equals(name,"VimTip.exe",StringComparison.OrdinalIgnoreCase)
                    || String.Equals(name,"VimTip-UI-Preview.exe",StringComparison.OrdinalIgnoreCase);
                if(p.SessionId==Process.GetCurrentProcess().SessionId && knownApp
                  && FileVersionInfo.GetVersionInfo(file).ProductName=="VimTip") found[id]=h;
                else if(Path.GetFileName(file).StartsWith("AutoHotkey",StringComparison.OrdinalIgnoreCase)) {
                    GetWindowText(h,s,s.Capacity);
                    if(s.ToString().IndexOf(@"\VimTip.ahk - AutoHotkey",StringComparison.OrdinalIgnoreCase)>=0)found[id]=h;
                }
            }} catch(System.ComponentModel.Win32Exception) {} catch(InvalidOperationException) {} catch(ArgumentException) {}
            return true;
        },IntPtr.Zero);
        if(found.Count==0)return true;
        if(MessageBox.Show(owner,"VimTip 正在运行。请松开当前组合键，点击“确定”让 VimTip 正常退出并继续。","关闭运行中的 VimTip",MessageBoxButtons.OKCancel,MessageBoxIcon.Information)!=DialogResult.OK)return false;
        foreach(var pair in found) {
            Process process;try {process=Process.GetProcessById(pair.Key);} catch(ArgumentException){continue;}
            using(process) {
                int actual;GetWindowThreadProcessId(pair.Value,out actual);
                if(actual!=pair.Key)continue;
                PostMessage(pair.Value,0x0010,IntPtr.Zero,IntPtr.Zero);
                if(!process.WaitForExit(5000))throw new IOException("VimTip 仍在运行。请从托盘正常退出后重试。");
            }
        }
        return true;
    }
}
internal sealed class Wizard : Form {
    readonly Layout paths;readonly bool removing;readonly CheckBox option=new CheckBox();
    readonly CheckBox launch=new CheckBox();readonly Button action=new Button();
    readonly Color ink=Color.FromArgb(27,60,48);
    readonly float deviceScale;
    int Px(int logical) { return (int)Math.Round(logical*deviceScale); }
    Rectangle Box(int x,int y,int w,int h) { return new Rectangle(Px(x),Px(y),Px(w),Px(h)); }
    internal Wizard(Layout p,bool remove) {
        paths=p;removing=remove;bool upgrade=Engine.Installed(p);
        Text=remove?"卸载 VimTip":"安装 VimTip"; Icon=Icon.ExtractAssociatedIcon(Application.ExecutablePath);
        AutoScaleMode=AutoScaleMode.None;
        FormBorderStyle=FormBorderStyle.FixedDialog;MaximizeBox=false;StartPosition=FormStartPosition.CenterScreen;
        using(var graphics=CreateGraphics())deviceScale=graphics.DpiX/96f;
        Font=new Font("Microsoft YaHei UI",12);BackColor=Color.FromArgb(247,249,247);
        Size content=new Size(Px(680),Px(440));
        Size frame=SizeFromClientSize(content)-content;
        Size available=Screen.FromHandle(Handle).WorkingArea.Size-frame;
        ClientSize=new Size(Math.Min(content.Width,available.Width),Math.Min(content.Height,available.Height));
        AutoScroll=true;AutoScrollMinSize=content;
        var pic=new PictureBox{Image=new Icon(Icon,new Size(Px(56),Px(56))).ToBitmap(),SizeMode=PictureBoxSizeMode.Zoom,Bounds=Box(32,28,56,56)};
        Controls.Add(pic);
        Label title=LabelAt(remove?"卸载 VimTip":upgrade?"更新 VimTip":"安装 VimTip",108,22,535,50);
        title.Font=new Font(Font.FontFamily,22,FontStyle.Bold);title.ForeColor=ink;
        LabelAt("Windows  x64     /     1.2.0",110,75,525,29).ForeColor=Color.DimGray;
        LabelAt(remove?"移除应用和快捷方式。个人设置将保留。":"为当前用户安装，可通过开始菜单打开。",34,132,608,34);
        var location=new TextBox{Text=p.Home,ReadOnly=true,Bounds=Box(34,183,610,36)};Controls.Add(location);
        option.Bounds=Box(34,240,605,36);option.Text=remove?"还原原脚本的登录启动项":"创建桌面快捷方式";
        option.Enabled=!remove||Engine.CanRestore(p);
        option.Checked=!remove && Links.ForApp(Engine.DesktopLink(p),p.App); Controls.Add(option);
        launch.Bounds=Box(34,289,605,36);launch.Text="安装完成后打开 VimTip";launch.Checked=true;launch.Visible=!remove;Controls.Add(launch);
        var cancel=new Button{Text="取消",Bounds=Box(362,365,120,46),DialogResult=DialogResult.Cancel};
        Controls.Add(cancel);CancelButton=cancel;
        action.Bounds=Box(498,365,146,46);action.Text=remove?"卸载":upgrade?"更新":"安装";
        action.BackColor=ink;action.ForeColor=Color.White;action.FlatStyle=FlatStyle.Flat;Controls.Add(action);
        AcceptButton=action;action.Click+=Apply;ActiveControl=action;
    }
    Label LabelAt(string text,int x,int y,int w,int h) {var l=new Label{Text=text,Bounds=Box(x,y,w,h)};Controls.Add(l);return l;}
    void Apply(object sender,EventArgs e) {
        action.Enabled=false;
        try {
            if(!Running.CloseApps(this))return;
            if(removing)Engine.Uninstall(paths,option.Checked);
            else Engine.Install(paths,option.Checked);
            if(!removing && launch.Checked)Process.Start(paths.App);
            DialogResult=DialogResult.OK;Close();
        } catch(Exception ex) {MessageBox.Show(this,ex.Message,Text,MessageBoxButtons.OK,MessageBoxIcon.Warning);}
        finally {action.Enabled=true;}
    }
}
internal static class Entry {
    [DllImport("user32.dll")] static extern bool SetProcessDPIAware();
    [STAThread] static int Main(string[] args) {
        try {
            SetProcessDPIAware();Application.EnableVisualStyles();Application.SetCompatibleTextRenderingDefault(false);
            Layout paths=Layout.Standard();
#if REMOVE
            if(args.Length==0 || args[0]!="--worker") {
                string tmp=Path.Combine(Path.GetTempPath(),"VimTip-Uninstall-"+Guid.NewGuid().ToString("N")+".exe");
                File.Copy(Application.ExecutablePath,tmp);
                Process.Start(tmp,"--worker "+Process.GetCurrentProcess().Id);return 0;
            }
            int pid;if(args.Length==2 && int.TryParse(args[1],out pid)) {
                try {using(var parent=Process.GetProcessById(pid))parent.WaitForExit(4000);} catch(ArgumentException){}
            }
            bool remove=true;
#else
            bool remove=false;
#endif
            using(var mutex=new Mutex(false,@"Local\VimTip.Setup."+System.Security.Principal.WindowsIdentity.GetCurrent().User.Value)) {
                bool acquired;
                try {acquired=mutex.WaitOne(0);} catch(AbandonedMutexException){acquired=true;}
                if(!acquired){MessageBox.Show("另一个安装或卸载窗口已打开。","VimTip");return 1;}
                try {using(var gui=new Wizard(paths,remove))return gui.ShowDialog()==DialogResult.OK?0:2;}
                finally {mutex.ReleaseMutex();}
            }
        } catch(Exception ex) {MessageBox.Show(ex.Message,"VimTip");return 1;}
    }
}
}

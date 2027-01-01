// Opens the embedded index.html in its own window, using the Edge that ships with Windows.
using System;
using System.Diagnostics;
using System.IO;
using System.Reflection;
using System.Windows.Forms;

[assembly: AssemblyTitle("Porchlight")]
[assembly: AssemblyVersion("1.0.0.0")]

static class Porchlight {
    [STAThread]
    static void Main() {
        try {
            string dir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "Porchlight");
            Directory.CreateDirectory(dir);
            string page = Path.Combine(dir, "index.html");
            using (Stream s = Assembly.GetExecutingAssembly().GetManifestResourceStream("index.html"))
            using (FileStream f = File.Create(page)) s.CopyTo(f);
            string url = new Uri(page).AbsoluteUri;
            foreach (Environment.SpecialFolder root in new[] { Environment.SpecialFolder.ProgramFilesX86, Environment.SpecialFolder.ProgramFiles }) {
                string edge = Path.Combine(Environment.GetFolderPath(root), @"Microsoft\Edge\Application\msedge.exe");
                if (!File.Exists(edge)) continue;
                Process.Start(edge, "--app=\"" + url + "\" --window-size=1100,820 --no-first-run --user-data-dir=\"" + Path.Combine(dir, "profile") + "\"");
                return;
            }
            Process.Start(url); // no Edge: use the default browser
        } catch (Exception e) {
            MessageBox.Show("Porchlight could not start.\n\n" + e.Message, "Porchlight");
        }
    }
}

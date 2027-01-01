@echo off
cd /d "%~dp0.."
if not exist dist mkdir dist
"%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\csc.exe" /nologo /target:winexe /out:dist\Porchlight.exe /resource:index.html,index.html /reference:System.Windows.Forms.dll windows\Porchlight.cs

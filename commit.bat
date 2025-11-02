@echo off
cd /d D:\GTA-RESHADE\resources\Helix-Core\[helix]\helix-core
git add .
git commit -F commit_msg.txt
git remote add origin https://github.com/Commander17X/Helix-framework-public.git
git branch -M main
git push -u origin main

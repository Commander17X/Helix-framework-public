@echo off
cd /d D:\GTA-RESHADE\resources\Helix-Core\[helix]\helix-core\src\components

powershell -Command "(Get-Content Vehicles\index.jsx) -replace 'function ComponentName', 'function Vehicles' | Set-Content Vehicles\index.jsx"
powershell -Command "(Get-Content Housing\index.jsx) -replace 'function ComponentName', 'function Housing' | Set-Content Housing\index.jsx"
powershell -Command "(Get-Content Staff\index.jsx) -replace 'function ComponentName', 'function Staff' | Set-Content Staff\index.jsx"
powershell -Command "(Get-Content Notifications\index.jsx) -replace 'function ComponentName', 'function Notifications' | Set-Content Notifications\index.jsx"
powershell -Command "(Get-Content RadialMenu\index.jsx) -replace 'function ComponentName', 'function RadialMenu' | Set-Content RadialMenu\index.jsx"
powershell -Command "(Get-Content Progress\index.jsx) -replace 'function ComponentName', 'function Progress' | Set-Content Progress\index.jsx"
powershell -Command "(Get-Content TextUI\index.jsx) -replace 'function ComponentName', 'function TextUI' | Set-Content TextUI\index.jsx"
powershell -Command "(Get-Content ContextMenu\index.jsx) -replace 'function ComponentName', 'function ContextMenu' | Set-Content ContextMenu\index.jsx"
powershell -Command "(Get-Content SkillCheck\index.jsx) -replace 'function ComponentName', 'function SkillCheck' | Set-Content SkillCheck\index.jsx"
powershell -Command "(Get-Content ActionPanel\index.jsx) -replace 'function ComponentName', 'function ActionPanel' | Set-Content ActionPanel\index.jsx"
powershell -Command "(Get-Content NPCDialog\index.jsx) -replace 'function ComponentName', 'function NPCDialog' | Set-Content NPCDialog\index.jsx"

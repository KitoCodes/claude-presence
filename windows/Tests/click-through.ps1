# Uses the real window like a person (or a screen reader) would: the welcome, the switch, closing it, and quitting.
#   powershell -File windows/Tests/click-through.ps1 <path to Claude-Presence.exe> <folder for screenshots>
param([string]$Exe, [string]$Pictures)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes, System.Windows.Forms, System.Drawing
$Exe = (Resolve-Path $Exe).Path
New-Item -ItemType Directory -Force $Pictures | Out-Null
$settings = Join-Path $env:APPDATA 'Claude Presence\settings.json'
$run = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
if (Test-Path $settings) { Remove-Item $settings }

function Until([string]$What, [scriptblock]$Check) {
  for ($i = 0; $i -lt 150; $i++) {
    $found = & $Check
    if ($found) { Write-Host "ok    $What"; return $found }
    Start-Sleep -Milliseconds 200
  }
  Snap 'failed'
  throw "Never happened: $What"
}
function Snap([string]$Name) {
  $screen = [System.Windows.Forms.SystemInformation]::VirtualScreen
  $bitmap = New-Object System.Drawing.Bitmap $screen.Width, $screen.Height
  $pen = [System.Drawing.Graphics]::FromImage($bitmap)
  $pen.CopyFromScreen($screen.Location, [System.Drawing.Point]::Empty, $screen.Size)
  $bitmap.Save((Join-Path $Pictures "screen-$Name.png"))
}
$ae = [System.Windows.Automation.AutomationElement]
function Named([string]$Name, $Kind) {
  $isName = New-Object System.Windows.Automation.PropertyCondition ($ae::NameProperty), $Name
  $isKind = New-Object System.Windows.Automation.PropertyCondition ($ae::ControlTypeProperty), $Kind
  $both = New-Object System.Windows.Automation.AndCondition $isName, $isKind
  $script:window.FindAll('Descendants', $both) | Where-Object { -not $_.Current.IsOffscreen } | Select-Object -First 1
}
$button = [System.Windows.Automation.ControlType]::Button
$edit = [System.Windows.Automation.ControlType]::Edit
$text = [System.Windows.Automation.ControlType]::Text
function Press([string]$Name) { (Until "found the button '$Name'" { Named $Name $button }).GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke() }
function Fill([string]$Name, [string]$Value) { (Until "found the box '$Name'" { Named $Name $edit }).GetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern).SetValue($Value) }
function Flip([string]$Name) { (Until "found the switch '$Name'" { Named $Name $button }).GetCurrentPattern([System.Windows.Automation.TogglePattern]::Pattern).Toggle() }
function Saved { if (Test-Path $settings) { Get-Content $settings -Raw | ConvertFrom-Json } }

$app = Start-Process $Exe -PassThru
try {
  $script:window = Until 'the window opened' {
    $title = New-Object System.Windows.Automation.PropertyCondition ($ae::NameProperty), 'Claude Presence'
    $mine = New-Object System.Windows.Automation.PropertyCondition ($ae::ProcessIdProperty), $app.Id
    $ae::RootElement.FindFirst('Children', (New-Object System.Windows.Automation.AndCondition $title, $mine))
  }
  Press 'Continue'
  Fill 'Your name' ('a' * 41)
  Until 'a long name is not accepted' { -not (Named 'Continue' $button).Current.IsEnabled } | Out-Null
  Fill 'Your name' 'Ana'
  Snap 'welcome'
  Press 'Continue'
  Fill 'Application ID' '1234'
  Until 'a short number is not accepted' { -not (Named 'Continue' $button).Current.IsEnabled } | Out-Null
  Fill 'Application ID' ' 123456789012345678 '
  Press 'Continue'
  Until 'nothing is on yet' { Named 'Your card is off' $text } | Out-Null
  Flip 'Show my card on Discord'
  Until 'it says that Discord is closed' { Named "Discord isn't open" $text } | Out-Null
  Flip 'Open when I sign in'
  $line = Until 'it will open at sign-in' { (Get-ItemProperty $run).'Claude Presence' }
  if ($line -ne "`"$Exe`" --quiet") { throw "Wrong sign-in line: $line" }
  Press 'Done'
  $now = Until 'the choices were saved' { $saved = Saved; if ($saved.welcomeSeen) { $saved } }
  if ($now.name -ne 'Ana' -or $now.applicationId -ne '123456789012345678' -or -not $now.on) { throw "Saved the wrong thing: $now" }
  Fill 'Your own logo' 'https://example.com/me.png'
  Until 'the logo was saved' { (Saved).logo -eq 'https://example.com/me.png' } | Out-Null
  Fill 'Your own logo' ''
  Until 'the logo was cleared' { (Saved).logo -eq '' } | Out-Null
  Start-Sleep 1
  Snap 'window'

  (Until 'found the dark colours' { Named 'Dark' ([System.Windows.Automation.ControlType]::RadioButton) }).GetCurrentPattern([System.Windows.Automation.SelectionItemPattern]::Pattern).Select()
  Until 'dark was saved' { (Saved).look -eq 'Dark' } | Out-Null
  Start-Sleep 1
  Snap 'dark'

  Flip 'Open when I sign in'
  Until 'it no longer opens at sign-in' { -not (Get-ItemProperty $run).'Claude Presence' } | Out-Null
  Flip 'Show my card on Discord'
  Until 'the card is off' { Named 'Your card is off' $text } | Out-Null
  Fill 'Your name' 'Bo'
  Until 'the new name was saved' { (Saved).name -eq 'Bo' } | Out-Null

  $script:window.GetCurrentPattern([System.Windows.Automation.WindowPattern]::Pattern).Close()
  Until 'closing was remembered' { (Saved).knowsAboutTray } | Out-Null
  # Windows 11 keeps new icons behind the small arrow by the clock. Only a picture to look at, so no arrow is fine.
  $isArrow = New-Object System.Windows.Automation.PropertyCondition ($ae::NameProperty), 'Show Hidden Icons'
  $arrow = $ae::RootElement.FindFirst('Descendants', $isArrow)
  if ($arrow) {
    $place = $arrow.Current.BoundingRectangle
    [System.Windows.Forms.Cursor]::Position = New-Object System.Drawing.Point ([int]($place.X + $place.Width / 2)), ([int]($place.Y + $place.Height / 2))
    Add-Type -Namespace Test -Name Mouse -MemberDefinition '[DllImport("user32.dll")] public static extern void mouse_event(int what, int x, int y, int data, int extra);'
    [Test.Mouse]::mouse_event(2, 0, 0, 0, 0); [Test.Mouse]::mouse_event(4, 0, 0, 0, 0)
  }
  Start-Sleep 2
  Snap 'tray'
  if ($app.HasExited) { throw 'Closing the window quit the app' }
  $quit = Start-Process $Exe '--quit' -PassThru -Wait
  if ($quit.ExitCode -ne 0) { throw 'It did not quit' }
  Until 'it quit' { $app.HasExited } | Out-Null
} finally {
  if (-not $app.HasExited) { $app.Kill() }
}

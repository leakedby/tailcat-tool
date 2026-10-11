<#
    Tailcat Tool - cong cu GUI cho tailcat (RDP qua tunnel)
    Phia Server (VPS): cai tailcat, chon DERP region, tao key, tu chay khi khoi dong, dong cong 3389
    Phia Client (PC):  cai tailcat, tao shortcut VPS-01, VPS-02... tu forward + mo RDP

    Chay:  irm https://raw.githubusercontent.com/leakedby/tailcat-tool/main/tailcat-tool.ps1 | iex
#>

# >>> SUA DONG NAY THANH LINK RAW CUA BAN SAU KHI DUA LEN GITHUB <<<
$ScriptUrl = 'https://raw.githubusercontent.com/leakedby/tailcat-tool/main/tailcat-tool.ps1'

[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

# ---------------------------------------------------------------------------
# Trang thai dung chung
# ---------------------------------------------------------------------------
$TT = @{
    InstallDir = Join-Path $env:ProgramFiles 'tailcat'
    ToolDir    = Join-Path $env:LOCALAPPDATA 'TailcatTool'
    TaskName   = 'tailcat-rdp'
    FwGroup    = 'TailcatTool'
    RdpFwGroup = '@FirewallAPI.dll,-28752'   # nhom "Remote Desktop", khong phu thuoc ngon ngu Windows
}
$TT.TailcatExe = Join-Path $TT.InstallDir 'tailcat.exe'
$TT.VpsDir     = Join-Path $TT.ToolDir 'vps'
$TT.ServerLog  = Join-Path $TT.ToolDir 'server.log'
$TT.ServerJson = Join-Path $TT.ToolDir 'server.json'

# ---------------------------------------------------------------------------
# Giao dien (XAML)
# ---------------------------------------------------------------------------
$Xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Tailcat Tool" Width="980" Height="800" MinWidth="760" MinHeight="600"
        WindowStartupLocation="CenterScreen" Background="#1A1B26" Foreground="#E6E6F0"
        FontFamily="Segoe UI" FontSize="13">
  <Window.Resources>
    <Style TargetType="Button">
      <Setter Property="Background" Value="#2D2D44"/>
      <Setter Property="Foreground" Value="#E6E6F0"/>
      <Setter Property="BorderBrush" Value="#3E3E5E"/>
      <Setter Property="Padding" Value="14,7"/>
      <Setter Property="Margin" Value="0,0,8,8"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}"
                    BorderThickness="1" CornerRadius="5" Padding="{TemplateBinding Padding}">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="bd" Property="BorderBrush" Value="#7AA2F7"/>
                <Setter TargetName="bd" Property="Background" Value="#3B3B5C"/>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Setter TargetName="bd" Property="Background" Value="#565F89"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False">
                <Setter TargetName="bd" Property="Opacity" Value="0.45"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="Accent" TargetType="Button" BasedOn="{StaticResource {x:Type Button}}">
      <Setter Property="Background" Value="#7AA2F7"/>
      <Setter Property="Foreground" Value="#1A1B26"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
    </Style>
    <Style x:Key="Danger" TargetType="Button" BasedOn="{StaticResource {x:Type Button}}">
      <Setter Property="Background" Value="#5C2B36"/>
      <Setter Property="BorderBrush" Value="#F7768E"/>
    </Style>
    <Style TargetType="TextBox">
      <Setter Property="Background" Value="#16161E"/>
      <Setter Property="Foreground" Value="#E6E6F0"/>
      <Setter Property="BorderBrush" Value="#3E3E5E"/>
      <Setter Property="CaretBrush" Value="#E6E6F0"/>
      <Setter Property="Padding" Value="6,5"/>
      <Setter Property="Margin" Value="0,0,0,8"/>
      <Setter Property="VerticalContentAlignment" Value="Center"/>
    </Style>
    <Style TargetType="PasswordBox">
      <Setter Property="Background" Value="#16161E"/>
      <Setter Property="Foreground" Value="#E6E6F0"/>
      <Setter Property="BorderBrush" Value="#3E3E5E"/>
      <Setter Property="CaretBrush" Value="#E6E6F0"/>
      <Setter Property="Padding" Value="6,5"/>
      <Setter Property="Margin" Value="0,0,0,8"/>
    </Style>
    <Style TargetType="ListBox">
      <Setter Property="Background" Value="#16161E"/>
      <Setter Property="Foreground" Value="#E6E6F0"/>
      <Setter Property="BorderBrush" Value="#3E3E5E"/>
      <Setter Property="FontFamily" Value="Consolas"/>
      <Setter Property="Margin" Value="0,0,0,8"/>
    </Style>
    <Style TargetType="GroupBox">
      <Setter Property="Foreground" Value="#7AA2F7"/>
      <Setter Property="BorderBrush" Value="#3E3E5E"/>
      <Setter Property="Padding" Value="10,8,10,2"/>
      <Setter Property="Margin" Value="0,0,0,12"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
    </Style>
    <Style TargetType="CheckBox">
      <Setter Property="Foreground" Value="#E6E6F0"/>
      <Setter Property="Margin" Value="0,2,0,10"/>
    </Style>
    <Style TargetType="TabItem">
      <Setter Property="Foreground" Value="#E6E6F0"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
      <Setter Property="FontSize" Value="14"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="TabItem">
            <Border x:Name="bd" Background="#24243A" BorderBrush="#3E3E5E" BorderThickness="1,1,1,0"
                    CornerRadius="6,6,0,0" Padding="20,9" Margin="0,0,4,0">
              <ContentPresenter ContentSource="Header"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsSelected" Value="True">
                <Setter TargetName="bd" Property="Background" Value="#7AA2F7"/>
                <Setter Property="Foreground" Value="#1A1B26"/>
              </Trigger>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="bd" Property="BorderBrush" Value="#7AA2F7"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
  </Window.Resources>

  <Grid Margin="14">
    <Grid.RowDefinitions>
      <RowDefinition Height="*"/>
      <RowDefinition Height="Auto"/>
      <RowDefinition Height="170"/>
    </Grid.RowDefinitions>

    <Grid Name="MainPanel" Grid.Row="0">
      <Grid.RowDefinitions>
        <RowDefinition Height="Auto"/>
        <RowDefinition Height="*"/>
      </Grid.RowDefinitions>

      <!-- Header -->
      <Border Grid.Row="0" Background="#24243A" CornerRadius="8" Padding="14,10" Margin="0,0,0,12">
        <DockPanel>
          <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
            <Button Name="btnInstall" Style="{StaticResource Accent}" Content="Tải / Cập nhật tailcat" Margin="0,0,8,0"/>
            <Button Name="btnAlias" Content="Tạo alias PowerShell" Margin="0"/>
          </StackPanel>
          <StackPanel VerticalAlignment="Center">
            <TextBlock Text="Tailcat Tool" FontSize="20" FontWeight="Bold" Foreground="#7AA2F7"/>
            <TextBlock Name="txtStatus" Text="Đang kiểm tra tailcat..." Foreground="#A9B1D6" TextTrimming="CharacterEllipsis"/>
          </StackPanel>
        </DockPanel>
      </Border>

      <TabControl Grid.Row="1" Background="#24243A" BorderBrush="#3E3E5E" Padding="12">

        <!-- ======================= SERVER ======================= -->
        <TabItem Header="  Server (VPS)  ">
          <ScrollViewer VerticalScrollBarVisibility="Auto">
            <StackPanel Margin="0,0,8,0">

              <GroupBox Header="1. Chọn DERP region (relay)">
                <StackPanel>
                  <TextBlock TextWrapping="Wrap" FontWeight="Normal" Foreground="#A9B1D6" Margin="0,0,0,8"
                             Text="Relay dùng để khởi tạo kết nối và làm đường dự phòng khi không đi thẳng được. VPS ở Mỹ, PC ở châu Á: nên chọn region nằm trên đường đi (US West, Singapore, Tokyo...)."/>
                  <WrapPanel>
                    <Button Name="btnLoadRegions" Content="Tải danh sách region"/>
                  </WrapPanel>
                  <ListBox Name="lstRegions" Height="150"/>
                  <TextBlock FontWeight="Normal" Margin="0,0,0,4" Text="Hoặc nhập ID / mã region / hostname DERP riêng (để trống = dùng mục đang chọn ở trên):"/>
                  <TextBox Name="txtRegionCustom"/>
                </StackPanel>
              </GroupBox>

              <GroupBox Header="2. Khoá máy chủ (key: default)">
                <StackPanel>
                  <WrapPanel>
                    <Button Name="btnDeleteKey" Style="{StaticResource Danger}" Content="Xoá key cũ"/>
                    <Button Name="btnCreateKey" Style="{StaticResource Accent}" Content="Tạo key mới với region đã chọn"/>
                    <Button Name="btnListKeys" Content="Xem các key đã lưu"/>
                  </WrapPanel>
                  <TextBlock FontWeight="Normal" Margin="0,0,0,4" Text="Địa chỉ tailcat của VPS (dán vào tab Client trên PC, giữ bí mật như mật khẩu):"/>
                  <DockPanel>
                    <Button Name="btnCopyServerAddr" DockPanel.Dock="Right" Content="Copy" Margin="8,0,0,8"/>
                    <TextBox Name="txtServerAddr" IsReadOnly="True" FontFamily="Consolas"/>
                  </DockPanel>
                </StackPanel>
              </GroupBox>

              <GroupBox Header="3. Tự chạy khi VPS khởi động">
                <StackPanel>
                  <Grid>
                    <Grid.ColumnDefinitions>
                      <ColumnDefinition Width="230"/>
                      <ColumnDefinition Width="*"/>
                    </Grid.ColumnDefinitions>
                    <Grid.RowDefinitions>
                      <RowDefinition/><RowDefinition/><RowDefinition/><RowDefinition/>
                    </Grid.RowDefinitions>
                    <TextBlock Grid.Row="0" FontWeight="Normal" VerticalAlignment="Center" Margin="0,0,0,8" Text="Cổng RDP trên VPS:"/>
                    <TextBox Grid.Row="0" Grid.Column="1" Name="txtServePort" Text="3389" Width="120" HorizontalAlignment="Left"/>
                    <TextBlock Grid.Row="1" FontWeight="Normal" VerticalAlignment="Center" Margin="0,0,0,8" Text="Chỉ cho phép client (tuỳ chọn):"/>
                    <TextBox Grid.Row="1" Grid.Column="1" Name="txtAllow" FontFamily="Consolas" ToolTip="nodekey:... lấy từ tab Client, mục Client key. Nhiều key cách nhau bằng dấu phẩy."/>
                    <TextBlock Grid.Row="2" FontWeight="Normal" VerticalAlignment="Center" Margin="0,0,0,8" Text="Chạy bằng tài khoản:"/>
                    <TextBlock Grid.Row="2" Grid.Column="1" Name="lblUser" FontWeight="Normal" VerticalAlignment="Center" Margin="0,0,0,8"/>
                    <TextBlock Grid.Row="3" FontWeight="Normal" VerticalAlignment="Center" Margin="0,0,0,8" Text="Mật khẩu Windows của tài khoản:"/>
                    <PasswordBox Grid.Row="3" Grid.Column="1" Name="pwdUser"/>
                  </Grid>
                  <WrapPanel>
                    <Button Name="btnInstallTask" Style="{StaticResource Accent}" Content="Cài tự khởi động"/>
                    <Button Name="btnTaskStatus" Content="Xem trạng thái"/>
                    <Button Name="btnRemoveTask" Style="{StaticResource Danger}" Content="Gỡ tự khởi động"/>
                  </WrapPanel>
                </StackPanel>
              </GroupBox>

              <GroupBox Header="4. Đóng cổng RDP với internet">
                <StackPanel>
                  <TextBlock TextWrapping="Wrap" FontWeight="Normal" Foreground="#E0AF68" Margin="0,0,0,8"
                             Text="Chỉ làm khi đã kết nối thử thành công qua tailcat VÀ đã reboot thử VPS. Hãy nhớ cách vào web console / VNC của nhà cung cấp VPS để dự phòng."/>
                  <WrapPanel>
                    <Button Name="btnBlockRdp" Style="{StaticResource Danger}" Content="Chặn RDP từ internet"/>
                    <Button Name="btnUnblockRdp" Content="Mở lại RDP"/>
                  </WrapPanel>
                </StackPanel>
              </GroupBox>

            </StackPanel>
          </ScrollViewer>
        </TabItem>

        <!-- ======================= CLIENT ======================= -->
        <TabItem Header="  Client (PC)  ">
          <ScrollViewer VerticalScrollBarVisibility="Auto">
            <StackPanel Margin="0,0,8,0">

              <GroupBox Header="1. Tạo shortcut kết nối VPS">
                <StackPanel>
                  <TextBlock FontWeight="Normal" Margin="0,0,0,4" Text="Địa chỉ tailcat của VPS (tc...):"/>
                  <DockPanel>
                    <Button Name="btnPing" DockPanel.Dock="Right" Content="Ping thử" Margin="8,0,0,8"/>
                    <TextBox Name="txtClientAddr" FontFamily="Consolas"/>
                  </DockPanel>
                  <Grid>
                    <Grid.ColumnDefinitions>
                      <ColumnDefinition Width="230"/>
                      <ColumnDefinition Width="*"/>
                    </Grid.ColumnDefinitions>
                    <Grid.RowDefinitions>
                      <RowDefinition/><RowDefinition/><RowDefinition/><RowDefinition/>
                    </Grid.RowDefinitions>
                    <TextBlock Grid.Row="0" FontWeight="Normal" VerticalAlignment="Center" Margin="0,0,0,8" Text="Tên shortcut:"/>
                    <TextBox Grid.Row="0" Grid.Column="1" Name="txtVpsName" Width="200" HorizontalAlignment="Left"/>
                    <TextBlock Grid.Row="1" FontWeight="Normal" VerticalAlignment="Center" Margin="0,0,0,8" Text="Cổng local trên PC:"/>
                    <TextBox Grid.Row="1" Grid.Column="1" Name="txtLocalPort" Width="120" HorizontalAlignment="Left"/>
                    <TextBlock Grid.Row="2" FontWeight="Normal" VerticalAlignment="Center" Margin="0,0,0,8" Text="Cổng RDP trên VPS:"/>
                    <TextBox Grid.Row="2" Grid.Column="1" Name="txtRemotePort" Text="3389" Width="120" HorizontalAlignment="Left"/>
                    <TextBlock Grid.Row="3" FontWeight="Normal" VerticalAlignment="Center" Margin="0,0,0,8" Text="User Windows trên VPS (tuỳ chọn):"/>
                    <TextBox Grid.Row="3" Grid.Column="1" Name="txtRdpUser" Text="Administrator" Width="200" HorizontalAlignment="Left"/>
                  </Grid>
                  <CheckBox Name="chkOptimize" IsChecked="True" FontWeight="Normal"
                            Content="Tối ưu cho đường truyền xa (màu 16-bit, tắt hình nền, hiệu ứng, font smoothing)"/>
                  <WrapPanel>
                    <Button Name="btnCreateShortcut" Style="{StaticResource Accent}" Content="Tạo shortcut ra Desktop"/>
                  </WrapPanel>
                </StackPanel>
              </GroupBox>

              <GroupBox Header="2. Các VPS đã tạo">
                <StackPanel>
                  <ListBox Name="lstVps" Height="120"/>
                  <WrapPanel>
                    <Button Name="btnRefreshVps" Content="Làm mới"/>
                    <Button Name="btnDeleteVps" Style="{StaticResource Danger}" Content="Xoá VPS đã chọn"/>
                  </WrapPanel>
                </StackPanel>
              </GroupBox>

              <GroupBox Header="3. Client key (dùng với ô 'Chỉ cho phép client' bên Server)">
                <StackPanel>
                  <TextBlock TextWrapping="Wrap" FontWeight="Normal" Foreground="#A9B1D6" Margin="0,0,0,8"
                             Text="Tạo danh tính riêng cho PC này. Dán nodekey vào tab Server để chỉ PC này vào được VPS, kể cả khi người khác biết địa chỉ tc..."/>
                  <WrapPanel>
                    <Button Name="btnClientKey" Content="Tạo client key"/>
                  </WrapPanel>
                  <DockPanel>
                    <Button Name="btnCopyClientKey" DockPanel.Dock="Right" Content="Copy" Margin="8,0,0,8"/>
                    <TextBox Name="txtClientKey" IsReadOnly="True" FontFamily="Consolas"/>
                  </DockPanel>
                </StackPanel>
              </GroupBox>

            </StackPanel>
          </ScrollViewer>
        </TabItem>
      </TabControl>
    </Grid>

    <TextBlock Grid.Row="1" Text="Nhật ký" Foreground="#A9B1D6" Margin="2,10,0,4"/>
    <TextBox Grid.Row="2" Name="txtLog" IsReadOnly="True" FontFamily="Consolas" FontSize="12"
             TextWrapping="Wrap" VerticalScrollBarVisibility="Auto" VerticalContentAlignment="Top" Margin="0"/>
  </Grid>
</Window>
'@

# ---------------------------------------------------------------------------
# Template script ket noi cho moi VPS (phia client)
# ---------------------------------------------------------------------------
$ConnectTemplate = @'
# __NAME__ - tạo bởi Tailcat Tool. Mở tunnel tailcat rồi mở Remote Desktop.
$Name       = '__NAME__'
$Tailcat    = '__EXE__'
$Addr       = '__ADDR__'
$LocalPort  = __LPORT__
$RemotePort = __RPORT__
$RdpFile    = '__RDP__'

Add-Type -AssemblyName PresentationFramework
function Show-Err([string]$m) { [void][System.Windows.MessageBox]::Show($m, "$Name - lỗi", 'OK', 'Error') }
function Test-LocalPort([int]$p) {
    $c = New-Object Net.Sockets.TcpClient
    try {
        $iar = $c.BeginConnect('127.0.0.1', $p, $null, $null)
        if ($iar.AsyncWaitHandle.WaitOne(500)) { $c.EndConnect($iar); return $true }
        return $false
    } catch { return $false } finally { $c.Close() }
}

if (-not (Test-Path $Tailcat)) {
    $cmd = Get-Command tailcat.exe -ErrorAction SilentlyContinue
    if ($cmd) { $Tailcat = $cmd.Source } else { Show-Err 'Không tìm thấy tailcat.exe. Hãy chạy lại Tailcat Tool để cài.'; return }
}

$fwd = $null
if (-not (Test-LocalPort $LocalPort)) {
    $fwd = Start-Process -FilePath $Tailcat -ArgumentList @('forward', $Addr, "$($LocalPort):$RemotePort") -WindowStyle Hidden -PassThru
    $deadline = (Get-Date).AddSeconds(30)
    while (-not (Test-LocalPort $LocalPort)) {
        if ($fwd.HasExited) { Show-Err "tailcat forward đã dừng (mã $($fwd.ExitCode)). Kiểm tra địa chỉ tc... và VPS có đang chạy tailcat serve không."; return }
        if ((Get-Date) -gt $deadline) { try { $fwd.Kill() } catch {}; Show-Err 'Hết 30 giây mà tailcat chưa mở được cổng local.'; return }
        Start-Sleep -Milliseconds 300
    }
}

$rdp = Start-Process -FilePath "$env:SystemRoot\System32\mstsc.exe" -ArgumentList "`"$RdpFile`"" -PassThru
$rdp.WaitForExit()
if ($fwd -and -not $fwd.HasExited) { try { $fwd.Kill() } catch {} }
'@

# ---------------------------------------------------------------------------
# Template vong lap giu tailcat serve luon chay (phia server)
# ---------------------------------------------------------------------------
$WatchdogTemplate = @'
$exe = '__EXE__'
$log = '__LOG__'
$a   = @(__ARGS__)
while ($true) {
    try { if ((Test-Path $log) -and ((Get-Item $log).Length -gt 5MB)) { Remove-Item $log -Force } } catch {}
    ('==== start ' + (Get-Date -Format s)) | Out-File -FilePath $log -Append -Encoding UTF8
    & $exe @a 2>&1 | ForEach-Object { "$_" } | Out-File -FilePath $log -Append -Encoding UTF8
    ('==== exit ' + $LASTEXITCODE + ' ' + (Get-Date -Format s)) | Out-File -FilePath $log -Append -Encoding UTF8
    Start-Sleep -Seconds 5
}
'@

# ---------------------------------------------------------------------------
# Tien ich chung
# ---------------------------------------------------------------------------
function Update-UI {
    if ($TT.Window) {
        $TT.Window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
    }
}

function Write-Log([string]$Msg) {
    $line = '[{0}] {1}' -f (Get-Date -Format 'HH:mm:ss'), $Msg
    if ($TT.txtLog) {
        $TT.txtLog.AppendText($line + "`r`n")
        $TT.txtLog.ScrollToEnd()
        Update-UI
    } else { Write-Host $line }
}

function Show-Msg([string]$Text, [string]$Icon = 'Information') {
    [void][System.Windows.MessageBox]::Show($TT.Window, $Text, 'Tailcat Tool', 'OK', $Icon)
}

function Confirm-Action([string]$Text) {
    return ([System.Windows.MessageBox]::Show($TT.Window, $Text, 'Xác nhận', 'YesNo', 'Warning') -eq 'Yes')
}

function Invoke-Busy([scriptblock]$Action) {
    $ErrorActionPreference = 'Stop'
    $TT.MainPanel.IsEnabled = $false
    $TT.Window.Cursor = [System.Windows.Input.Cursors]::Wait
    Update-UI
    try { & $Action }
    catch {
        Write-Log ('LỖI: ' + $_.Exception.Message)
        Show-Msg $_.Exception.Message 'Error'
    }
    finally {
        $TT.MainPanel.IsEnabled = $true
        $TT.Window.Cursor = $null
    }
}

function Write-Utf8Bom([string]$Path, [string]$Text) {
    [IO.File]::WriteAllText($Path, $Text, (New-Object Text.UTF8Encoding $true))
}

function Esc([string]$s) { return $s.Replace("'", "''") }

function Get-TailcatPath {
    if (Test-Path $TT.TailcatExe) { return $TT.TailcatExe }
    $c = Get-Command tailcat.exe -ErrorAction SilentlyContinue
    if ($c) { return $c.Source }
    return $null
}

function Invoke-Tailcat([string[]]$Arguments, [switch]$Quiet) {
    $exe = Get-TailcatPath
    if (-not $exe) { throw 'Chưa cài tailcat. Bấm "Tải / Cập nhật tailcat" trước.' }
    $argString = ($Arguments | ForEach-Object {
        if ($_ -match '[\s"]') { '"' + ($_ -replace '"', '\"') + '"' } else { $_ }
    }) -join ' '
    if (-not $Quiet) { Write-Log "> tailcat $argString" }

    $psi = New-Object Diagnostics.ProcessStartInfo
    $psi.FileName = $exe
    $psi.Arguments = $argString
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.RedirectStandardInput = $true
    $psi.StandardOutputEncoding = [Text.Encoding]::UTF8
    $psi.StandardErrorEncoding = [Text.Encoding]::UTF8

    $p = [Diagnostics.Process]::Start($psi)
    $p.StandardInput.Close()
    $o = $p.StandardOutput.ReadToEndAsync()
    $e = $p.StandardError.ReadToEndAsync()
    while (-not $p.WaitForExit(100)) { Update-UI }
    $p.WaitForExit()

    $out = $o.Result; $err = $e.Result
    $all = (@($out, $err) | Where-Object { $_ }) -join "`n"
    if (-not $Quiet) {
        foreach ($l in ($all -split "`r?`n")) { if ($l.Trim()) { Write-Log "  $l" } }
        if ($p.ExitCode -ne 0) { Write-Log "  (mã thoát $($p.ExitCode))" }
    }
    return [pscustomobject]@{ ExitCode = $p.ExitCode; All = $all }
}

function Update-Status {
    $exe = Get-TailcatPath
    if ($exe) {
        $v = ((Invoke-Tailcat @('--version') -Quiet).All -split "`r?`n" | Where-Object { $_.Trim() } | Select-Object -First 1)
        $TT.txtStatus.Text = "tailcat: $v   |   $exe"
    } else {
        $TT.txtStatus.Text = 'tailcat: chưa cài. Bấm "Tải / Cập nhật tailcat".'
    }
}

# ---------------------------------------------------------------------------
# Cai dat tailcat + alias
# ---------------------------------------------------------------------------
function Get-ServeProcesses {
    Get-CimInstance Win32_Process -Filter "Name='tailcat.exe'" -ErrorAction SilentlyContinue |
        Where-Object { $_.CommandLine -match '\sserve(\s|$)' }
}

function Stop-ServeProcesses {
    foreach ($p in @(Get-ServeProcesses)) { $p | Invoke-CimMethod -MethodName Terminate | Out-Null }
}

function Add-ToMachinePath([string]$Dir) {
    $key = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Environment'
    $raw = (Get-Item $key).GetValue('Path', '', 'DoNotExpandEnvironmentNames')
    $parts = @($raw -split ';' | Where-Object { $_ })
    if ($parts -notcontains $Dir) {
        Set-ItemProperty -Path $key -Name Path -Value (($parts + $Dir) -join ';') -Type ExpandString
        # Gui thong bao doi bien moi truong cho cac cua so moi
        [Environment]::SetEnvironmentVariable('TAILCAT_TOOL_TMP', '1', 'User')
        [Environment]::SetEnvironmentVariable('TAILCAT_TOOL_TMP', $null, 'User')
        Write-Log "Đã thêm $Dir vào PATH hệ thống (mở cửa sổ CMD/PowerShell mới để dùng lệnh tailcat)."
    }
    if (($env:Path -split ';') -notcontains $Dir) { $env:Path = "$env:Path;$Dir" }
}

function Install-Tailcat {
    Write-Log 'Đang lấy bản phát hành mới nhất của tailscale/tailcat...'
    $rel = Invoke-RestMethod -Uri 'https://api.github.com/repos/tailscale/tailcat/releases/latest' `
        -Headers @{ 'User-Agent' = 'TailcatTool' } -UseBasicParsing
    $archRe = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'arm64|aarch64' } else { 'amd64|x86_64|x64' }
    $asset = $rel.assets | Where-Object {
        $_.name -match 'windows' -and $_.name -match $archRe -and $_.name -match '\.zip$'
    } | Select-Object -First 1
    if (-not $asset) { throw "Không tìm thấy bản Windows ($env:PROCESSOR_ARCHITECTURE) trong $($rel.tag_name)." }
    Write-Log "Phiên bản: $($rel.tag_name)  -  file: $($asset.name)"

    $tmp = Join-Path $env:TEMP ('tailcat_' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $tmp -Force | Out-Null
    $zip = Join-Path $tmp $asset.name
    $pp = $ProgressPreference; $ProgressPreference = 'SilentlyContinue'
    try { Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $zip -UseBasicParsing }
    finally { $ProgressPreference = $pp }
    Write-Log 'Đã tải xong, đang giải nén...'
    Expand-Archive -Path $zip -DestinationPath $tmp -Force
    $found = Get-ChildItem -Path $tmp -Recurse -Filter 'tailcat.exe' | Select-Object -First 1
    if (-not $found) { throw 'Không thấy tailcat.exe trong file zip.' }

    # Dung cac tien trinh dang dung file cu
    $task = Get-ScheduledTask -TaskName $TT.TaskName -ErrorAction SilentlyContinue
    $restartTask = $task -and $task.State -eq 'Running'
    $running = @(Get-Process -Name tailcat -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $TT.TailcatExe })
    if ($restartTask -or $running.Count -gt 0) {
        if (-not (Confirm-Action "tailcat đang chạy ($($running.Count) tiến trình). Dừng tạm để cập nhật?`nKết nối hiện tại qua tailcat sẽ bị ngắt.")) {
            throw 'Đã huỷ cập nhật.'
        }
        if ($task) { Stop-ScheduledTask -TaskName $TT.TaskName -ErrorAction SilentlyContinue }
        $running | Stop-Process -Force -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 1
    }

    New-Item -ItemType Directory -Path $TT.InstallDir -Force | Out-Null
    Copy-Item -Path $found.FullName -Destination $TT.TailcatExe -Force
    Remove-Item -Path $tmp -Recurse -Force -ErrorAction SilentlyContinue
    Write-Log "Đã cài vào $($TT.TailcatExe)"
    Add-ToMachinePath $TT.InstallDir

    if ($restartTask) { Start-ScheduledTask -TaskName $TT.TaskName; Write-Log 'Đã chạy lại task tự khởi động.' }
    Update-Status
}

function Set-TailcatAlias {
    if (-not (Test-Path $TT.TailcatExe)) { throw 'Chưa cài tailcat.' }
    $docs = [Environment]::GetFolderPath('MyDocuments')
    $profiles = @(
        (Join-Path $docs 'WindowsPowerShell\profile.ps1'),   # Windows PowerShell 5.1
        (Join-Path $docs 'PowerShell\profile.ps1')           # PowerShell 7
    )
    $line = "Set-Alias -Name tailcat -Value '$(Esc $TT.TailcatExe)'  # TailcatTool"
    foreach ($pf in $profiles) {
        New-Item -ItemType Directory -Path (Split-Path $pf) -Force | Out-Null
        $content = if (Test-Path $pf) { [string](Get-Content -Path $pf -Raw) } else { '' }
        if ($content -match '(?m)^.*# TailcatTool\s*$') {
            $content = [regex]::Replace($content, '(?m)^.*# TailcatTool[ \t]*\r?$', $line.Replace('$', '$$'))
        } else {
            if ($content -and -not $content.EndsWith("`n")) { $content += "`r`n" }
            $content += $line + "`r`n"
        }
        Write-Utf8Bom $pf $content
        Write-Log "Đã thêm alias vào $pf"
    }

    $cu = Get-ExecutionPolicy -Scope CurrentUser
    $lm = Get-ExecutionPolicy -Scope LocalMachine
    $eff = if ($cu -ne 'Undefined') { $cu } else { $lm }
    if ($eff -in @('Restricted', 'AllSigned', 'Undefined')) {
        if (Confirm-Action "ExecutionPolicy hiện tại ($eff) có thể chặn file profile, alias sẽ không có tác dụng.`nĐặt ExecutionPolicy = RemoteSigned cho user hiện tại?") {
            Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force
            Write-Log 'Đã đặt ExecutionPolicy CurrentUser = RemoteSigned.'
        }
    }
    Write-Log 'Mở cửa sổ PowerShell mới rồi gõ: tailcat --version'
}

# ---------------------------------------------------------------------------
# Server: region + key
# ---------------------------------------------------------------------------
function Reset-RegionList {
    $TT.lstRegions.Items.Clear()
    [void]$TT.lstRegions.Items.Add('AUTO   |  Tự chọn region gần VPS nhất (--fixed-region)')
    $TT.lstRegions.SelectedIndex = 0
}

function Get-Regions {
    $r = Invoke-Tailcat @('genkey', '--region=list') -Quiet
    if ($r.ExitCode -ne 0) { throw "Không lấy được danh sách region:`n$($r.All)" }
    Reset-RegionList
    $n = 0
    foreach ($l in ($r.All -split "`r?`n")) {
        $t = $l.TrimEnd()
        if ($t.Trim() -and $t -match '\d' -and -not $t.TrimStart().StartsWith('#')) {
            [void]$TT.lstRegions.Items.Add($t); $n++
        }
    }
    Write-Log "Đã tải $n region. Chọn một dòng hoặc giữ AUTO."
}

function Get-RegionArg {
    $custom = $TT.txtRegionCustom.Text.Trim()
    if ($custom) { return "--region=$custom" }
    $sel = [string]$TT.lstRegions.SelectedItem
    if (-not $sel -or $TT.lstRegions.SelectedIndex -le 0) { return '--fixed-region' }
    $m = [regex]::Match($sel, '\b(\d+)\b')
    if (-not $m.Success) { throw "Không đọc được ID region từ dòng:`n$sel`nHãy nhập ID vào ô bên dưới danh sách." }
    return "--region=$($m.Groups[1].Value)"
}

function Save-ServerAddress([string]$Addr) {
    New-Item -ItemType Directory -Path $TT.ToolDir -Force | Out-Null
    @{ Address = $Addr; Updated = (Get-Date).ToString('s') } | ConvertTo-Json | Set-Content -Path $TT.ServerJson -Encoding UTF8
    $TT.txtServerAddr.Text = $Addr
}

function Restart-ServerTaskIfAny {
    $task = Get-ScheduledTask -TaskName $TT.TaskName -ErrorAction SilentlyContinue
    if ($task) {
        Stop-ScheduledTask -TaskName $TT.TaskName -ErrorAction SilentlyContinue
        Stop-ServeProcesses
        Start-ScheduledTask -TaskName $TT.TaskName
        Write-Log 'Đã khởi động lại task tự chạy để dùng key mới.'
    }
}

function Remove-ServerKey {
    if (-not (Confirm-Action "Xoá key 'default'?`nĐịa chỉ tc... hiện tại sẽ KHÔNG dùng được nữa, mọi shortcut trên PC phải tạo lại.")) { return }
    $r = Invoke-Tailcat @('genkey', '--delete', '--key=default')
    if ($r.ExitCode -eq 0) { $TT.txtServerAddr.Text = ''; Write-Log 'Đã xoá key default.' }
    else { throw "Xoá key thất bại:`n$($r.All)" }
}

function New-ServerKey {
    $regionArg = Get-RegionArg
    Write-Log "Tạo key với $regionArg ..."
    $r = Invoke-Tailcat @('genkey', '--key=default', $regionArg)
    if ($r.ExitCode -ne 0) {
        throw "Tạo key thất bại. Nếu key 'default' đã tồn tại, bấm 'Xoá key cũ' trước.`n`n$($r.All)"
    }
    $addr = [regex]::Match($r.All, '\btc[A-Za-z0-9_-]{30,}').Value
    if ($addr) {
        Save-ServerAddress $addr
        Write-Log 'Địa chỉ mới đã hiện ở ô bên dưới. Dán nó vào tab Client trên PC.'
    } else {
        Write-Log 'Không tìm thấy địa chỉ trong kết quả, xem nhật ký phía trên.'
    }
    Restart-ServerTaskIfAny
}

# ---------------------------------------------------------------------------
# Server: tu khoi dong + firewall
# ---------------------------------------------------------------------------
function Install-ServerTask {
    if (-not (Test-Path $TT.TailcatExe)) { throw 'Chưa cài tailcat.' }
    $port = 0
    if (-not [int]::TryParse($TT.txtServePort.Text.Trim(), [ref]$port) -or $port -lt 1 -or $port -gt 65535) { throw 'Cổng RDP không hợp lệ.' }
    $allow = ($TT.txtAllow.Text -replace '\s', '')
    if ($allow) {
        foreach ($k in $allow.Split(',')) { if ($k -notmatch '^nodekey:[0-9a-f]{64}$') { throw "Client key không hợp lệ: $k" } }
    }
    $pw = $TT.pwdUser.Password
    if (-not $pw) { throw 'Nhập mật khẩu Windows của tài khoản đang đăng nhập (để task chạy cả khi chưa ai đăng nhập).' }
    $user = "$env:USERDOMAIN\$env:USERNAME"

    $serveArgs = @('serve')
    if ($allow) { $serveArgs += "--allow=$allow" }
    $serveArgs += "$port"
    $argLiteral = ($serveArgs | ForEach-Object { "'" + (Esc $_) + "'" }) -join ', '

    New-Item -ItemType Directory -Path $TT.ToolDir -Force | Out-Null
    $script = $WatchdogTemplate.Replace('__EXE__', (Esc $TT.TailcatExe)).Replace('__LOG__', (Esc $TT.ServerLog)).Replace('__ARGS__', $argLiteral)
    $enc = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($script))

    $action   = New-ScheduledTaskAction -Execute "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" `
                  -Argument "-NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -EncodedCommand $enc" `
                  -WorkingDirectory $TT.InstallDir
    $trigger  = New-ScheduledTaskTrigger -AtStartup
    $settings = New-ScheduledTaskSettingsSet -ExecutionTimeLimit ([TimeSpan]::Zero) -RestartCount 999 `
                  -RestartInterval (New-TimeSpan -Minutes 1) -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
                  -StartWhenAvailable -MultipleInstances IgnoreNew

    if (Get-ScheduledTask -TaskName $TT.TaskName -ErrorAction SilentlyContinue) {
        Stop-ScheduledTask -TaskName $TT.TaskName -ErrorAction SilentlyContinue
        Unregister-ScheduledTask -TaskName $TT.TaskName -Confirm:$false
    }
    Stop-ServeProcesses

    Register-ScheduledTask -TaskName $TT.TaskName -Action $action -Trigger $trigger -Settings $settings `
        -User $user -Password $pw -RunLevel Highest `
        -Description 'tailcat serve RDP - tạo bởi Tailcat Tool' | Out-Null
    $TT.pwdUser.Clear()
    Write-Log "Đã tạo task '$($TT.TaskName)' chạy bằng $user."
    Write-Log "Lệnh: tailcat $($serveArgs -join ' ')"

    Start-ScheduledTask -TaskName $TT.TaskName
    Start-Sleep -Seconds 4
    Show-ServerStatus
    Write-Log 'Nếu đang chạy tay "tailcat serve" trong cửa sổ khác, hãy tắt cửa sổ đó. Nên reboot VPS để kiểm tra.'
}

function Show-ServerStatus {
    $task = Get-ScheduledTask -TaskName $TT.TaskName -ErrorAction SilentlyContinue
    if ($task) { Write-Log "Task '$($TT.TaskName)': $($task.State)" } else { Write-Log 'Chưa cài task tự khởi động.' }
    $procs = @(Get-ServeProcesses)
    Write-Log "Tiến trình tailcat serve đang chạy: $($procs.Count)"
    foreach ($p in $procs) { Write-Log "  PID $($p.ProcessId): $($p.CommandLine)" }
    if (Test-Path $TT.ServerLog) {
        $tail = @(Get-Content -Path $TT.ServerLog -Tail 8 -ErrorAction SilentlyContinue)
        if ($tail.Count) { Write-Log "Log ($($TT.ServerLog)):"; foreach ($l in $tail) { Write-Log "  $l" } }
        $addr = [regex]::Matches(($tail -join "`n"), '\btc[A-Za-z0-9_-]{30,}') | Select-Object -Last 1
        if ($addr -and -not $TT.txtServerAddr.Text) { $TT.txtServerAddr.Text = $addr.Value }
    }
    $fw = Get-NetFirewallRule -Group $TT.FwGroup -ErrorAction SilentlyContinue
    Write-Log ('Chặn RDP từ internet: ' + $(if ($fw) { 'ĐANG BẬT' } else { 'chưa bật' }))
}

function Remove-ServerTask {
    if (-not (Confirm-Action "Gỡ task tự khởi động và dừng tailcat serve?`nNếu đã chặn RDP từ internet, bạn sẽ mất kết nối qua tailcat!")) { return }
    if (Get-ScheduledTask -TaskName $TT.TaskName -ErrorAction SilentlyContinue) {
        Stop-ScheduledTask -TaskName $TT.TaskName -ErrorAction SilentlyContinue
        Unregister-ScheduledTask -TaskName $TT.TaskName -Confirm:$false
    }
    Stop-ServeProcesses
    Write-Log 'Đã gỡ task tự khởi động.'
}

function Block-PublicRdp {
    $task = Get-ScheduledTask -TaskName $TT.TaskName -ErrorAction SilentlyContinue
    if (-not $task -or $task.State -ne 'Running') {
        if (-not (Confirm-Action 'Task tailcat CHƯA chạy. Chặn RDP lúc này có thể khoá bạn ra ngoài. Vẫn tiếp tục?')) { return }
    }
    if (-not (Confirm-Action "Bạn đã kết nối thử thành công qua tailcat và đã reboot thử VPS chưa?`n`nChọn Yes để chặn RDP từ internet (kết nối qua tailcat vẫn hoạt động).")) { return }
    $port = [int]$TT.txtServePort.Text.Trim()
    Disable-NetFirewallRule -Group $TT.RdpFwGroup -ErrorAction SilentlyContinue
    Remove-NetFirewallRule -Group $TT.FwGroup -ErrorAction SilentlyContinue
    New-NetFirewallRule -DisplayName "Tailcat Tool - Block RDP TCP $port" -Group $TT.FwGroup -Direction Inbound -Protocol TCP -LocalPort $port -Action Block | Out-Null
    New-NetFirewallRule -DisplayName "Tailcat Tool - Block RDP UDP $port" -Group $TT.FwGroup -Direction Inbound -Protocol UDP -LocalPort $port -Action Block | Out-Null
    Write-Log "Đã chặn cổng $port (TCP+UDP) từ bên ngoài. Kết nối loopback của tailcat không bị ảnh hưởng."
    Write-Log 'Nhớ đóng thêm cổng này trong firewall / security group của nhà cung cấp VPS.'
}

function Unblock-PublicRdp {
    Remove-NetFirewallRule -Group $TT.FwGroup -ErrorAction SilentlyContinue
    Enable-NetFirewallRule -Group $TT.RdpFwGroup -ErrorAction SilentlyContinue
    Write-Log 'Đã gỡ luật chặn và bật lại luật Remote Desktop mặc định.'
}

# ---------------------------------------------------------------------------
# Client: shortcut VPS
# ---------------------------------------------------------------------------
function Get-UsedPorts {
    $ports = @()
    foreach ($f in @(Get-ChildItem -Path $TT.VpsDir -Filter '*.ps1' -ErrorAction SilentlyContinue)) {
        $m = [regex]::Match((Get-Content -Path $f.FullName -Raw), '(?m)^\$LocalPort\s*=\s*(\d+)')
        if ($m.Success) { $ports += [int]$m.Groups[1].Value }
    }
    return $ports
}

function Update-ClientDefaults {
    $desk = [Environment]::GetFolderPath('Desktop')
    $n = 1
    while ((Test-Path (Join-Path $TT.VpsDir ('VPS-{0:D2}.ps1' -f $n))) -or (Test-Path (Join-Path $desk ('VPS-{0:D2}.lnk' -f $n)))) { $n++ }
    $TT.txtVpsName.Text = 'VPS-{0:D2}' -f $n
    $used = Get-UsedPorts
    $port = 13388 + $n
    while ($used -contains $port) { $port++ }
    $TT.txtLocalPort.Text = [string]$port
}

function Update-VpsList {
    $TT.lstVps.Items.Clear()
    foreach ($f in @(Get-ChildItem -Path $TT.VpsDir -Filter '*.ps1' -ErrorAction SilentlyContinue | Sort-Object Name)) {
        $c = Get-Content -Path $f.FullName -Raw
        $p = [regex]::Match($c, '(?m)^\$LocalPort\s*=\s*(\d+)').Groups[1].Value
        $a = [regex]::Match($c, "(?m)^\`$Addr\s*=\s*'([^']*)'").Groups[1].Value
        if ($a.Length -gt 24) { $a = $a.Substring(0, 24) + '...' }
        [void]$TT.lstVps.Items.Add(('{0,-14} 127.0.0.1:{1,-6} {2}' -f $f.BaseName, $p, $a))
    }
}

function New-VpsShortcut {
    if (-not (Get-TailcatPath)) { throw 'Chưa cài tailcat trên PC này.' }
    $exe = Get-TailcatPath
    $addr = ($TT.txtClientAddr.Text -replace '\s', '')
    if ($addr -notmatch '^tc[A-Za-z0-9_-]{20,}$' -and $addr -notmatch '^[A-Za-z0-9.-]+\.[A-Za-z]{2,}$') {
        throw 'Địa chỉ không hợp lệ. Dán địa chỉ tc... lấy từ tab Server trên VPS.'
    }
    $name = $TT.txtVpsName.Text.Trim()
    if (-not $name -or $name.IndexOfAny([IO.Path]::GetInvalidFileNameChars()) -ge 0) { throw 'Tên shortcut không hợp lệ.' }
    $lport = 0; $rport = 0
    if (-not [int]::TryParse($TT.txtLocalPort.Text.Trim(), [ref]$lport) -or $lport -lt 1024 -or $lport -gt 65535) { throw 'Cổng local phải từ 1024 đến 65535.' }
    if (-not [int]::TryParse($TT.txtRemotePort.Text.Trim(), [ref]$rport) -or $rport -lt 1 -or $rport -gt 65535) { throw 'Cổng RDP trên VPS không hợp lệ.' }

    New-Item -ItemType Directory -Path $TT.VpsDir -Force | Out-Null
    $ps1 = Join-Path $TT.VpsDir "$name.ps1"
    $rdpPath = Join-Path $TT.VpsDir "$name.rdp"
    $lnk = Join-Path ([Environment]::GetFolderPath('Desktop')) "$name.lnk"

    if (Test-Path $ps1) {
        if (-not (Confirm-Action "$name đã tồn tại. Ghi đè?")) { return }
    } elseif ((Get-UsedPorts) -contains $lport) {
        throw "Cổng local $lport đang được VPS khác dùng. Chọn cổng khác."
    }

    # File .rdp
    $rdp = @(
        "full address:s:127.0.0.1:$lport",
        'screen mode id:i:2',
        'use multimon:i:0',
        'bitmapcachepersistenable:i:1',
        'compression:i:1'
    )
    $user = $TT.txtRdpUser.Text.Trim()
    if ($user) { $rdp += "username:s:$user" }
    if ($TT.chkOptimize.IsChecked) {
        $rdp += @(
            'connection type:i:2',
            'networkautodetect:i:0',
            'bandwidthautodetect:i:1',
            'session bpp:i:16',
            'disable wallpaper:i:1',
            'allow font smoothing:i:0',
            'allow desktop composition:i:0',
            'disable full window drag:i:1',
            'disable menu anims:i:1',
            'disable cursor setting:i:0'
        )
    } else {
        $rdp += @('session bpp:i:32', 'networkautodetect:i:1', 'bandwidthautodetect:i:1')
    }
    [IO.File]::WriteAllLines($rdpPath, [string[]]$rdp, [Text.Encoding]::Unicode)

    # Script ket noi
    $script = $ConnectTemplate.Replace('__NAME__', (Esc $name)).Replace('__EXE__', (Esc $exe)).Replace('__ADDR__', (Esc $addr)).
        Replace('__LPORT__', [string]$lport).Replace('__RPORT__', [string]$rport).Replace('__RDP__', (Esc $rdpPath))
    Write-Utf8Bom $ps1 $script

    # Shortcut tren Desktop
    $ws = New-Object -ComObject WScript.Shell
    $sc = $ws.CreateShortcut($lnk)
    $sc.TargetPath = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
    $sc.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$ps1`""
    $sc.WorkingDirectory = $TT.VpsDir
    $sc.IconLocation = "$env:SystemRoot\System32\mstsc.exe,0"
    $sc.WindowStyle = 7
    $sc.Description = "Kết nối $name qua tailcat"
    $sc.Save()

    Write-Log "Đã tạo shortcut $lnk  (127.0.0.1:$lport -> VPS:$rport)"
    Update-VpsList
    Update-ClientDefaults
    Show-Msg "Đã tạo shortcut '$name' trên Desktop.`nNhấp đúp để kết nối."
}

function Remove-SelectedVps {
    $sel = [string]$TT.lstVps.SelectedItem
    if (-not $sel) { throw 'Chọn một VPS trong danh sách trước.' }
    $name = ($sel -split '\s+')[0]
    if (-not (Confirm-Action "Xoá $name (shortcut Desktop + file cấu hình)?")) { return }
    Remove-Item -Path (Join-Path $TT.VpsDir "$name.ps1"), (Join-Path $TT.VpsDir "$name.rdp") -Force -ErrorAction SilentlyContinue
    Remove-Item -Path (Join-Path ([Environment]::GetFolderPath('Desktop')) "$name.lnk") -Force -ErrorAction SilentlyContinue
    Write-Log "Đã xoá $name."
    Update-VpsList
    Update-ClientDefaults
}

function Test-ClientPing {
    $addr = ($TT.txtClientAddr.Text -replace '\s', '')
    if (-not $addr) { throw 'Nhập địa chỉ tc... trước.' }
    Write-Log 'Đang ping (tối đa ~10 giây)... "via DERP" = đi qua relay, "via IP:port" = kết nối thẳng.'
    $r = Invoke-Tailcat @('ping', '--until-direct', $addr)
    if ($r.ExitCode -eq 0) { Write-Log 'Đã có đường kết nối thẳng (direct). Tốt!' }
    else { Write-Log 'Chưa đi thẳng được, đang dùng relay. Vẫn dùng được nhưng có thể chậm hơn.' }
}

function New-ClientKey {
    $r = Invoke-Tailcat @('genkey', '--client', '--key=client-default')
    $nk = [regex]::Match($r.All, 'nodekey:[0-9a-f]{64}').Value
    if ($nk) {
        $TT.txtClientKey.Text = $nk
        Write-Log 'Copy nodekey này, dán vào ô "Chỉ cho phép client" ở tab Server trên VPS rồi bấm "Cài tự khởi động" lại.'
    } else {
        throw "Không tạo được client key (có thể đã tồn tại).`n`n$($r.All)"
    }
}

# ---------------------------------------------------------------------------
# Khoi chay giao dien
# ---------------------------------------------------------------------------
function Start-TailcatToolUI {
    Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

    [xml]$xml = $Xaml
    $TT.Window = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xml))
    foreach ($node in $xml.SelectNodes('//*[@Name]')) {
        $TT[$node.Name] = $TT.Window.FindName($node.Name)
    }

    $TT.lblUser.Text = "$env:USERDOMAIN\$env:USERNAME"
    Reset-RegionList
    if (Test-Path $TT.ServerJson) {
        try { $TT.txtServerAddr.Text = (Get-Content -Path $TT.ServerJson -Raw | ConvertFrom-Json).Address } catch {}
    }

    # Header
    $TT.btnInstall.Add_Click({ Invoke-Busy { Install-Tailcat } })
    $TT.btnAlias.Add_Click({ Invoke-Busy { Set-TailcatAlias } })
    # Server
    $TT.btnLoadRegions.Add_Click({ Invoke-Busy { Get-Regions } })
    $TT.btnDeleteKey.Add_Click({ Invoke-Busy { Remove-ServerKey } })
    $TT.btnCreateKey.Add_Click({ Invoke-Busy { New-ServerKey } })
    $TT.btnListKeys.Add_Click({ Invoke-Busy { [void](Invoke-Tailcat @('genkey', '--list')) } })
    $TT.btnCopyServerAddr.Add_Click({
        if ($TT.txtServerAddr.Text) { [System.Windows.Clipboard]::SetText($TT.txtServerAddr.Text); Write-Log 'Đã copy địa chỉ server.' }
    })
    $TT.btnInstallTask.Add_Click({ Invoke-Busy { Install-ServerTask } })
    $TT.btnTaskStatus.Add_Click({ Invoke-Busy { Show-ServerStatus } })
    $TT.btnRemoveTask.Add_Click({ Invoke-Busy { Remove-ServerTask } })
    $TT.btnBlockRdp.Add_Click({ Invoke-Busy { Block-PublicRdp } })
    $TT.btnUnblockRdp.Add_Click({ Invoke-Busy { Unblock-PublicRdp } })
    # Client
    $TT.btnPing.Add_Click({ Invoke-Busy { Test-ClientPing } })
    $TT.btnCreateShortcut.Add_Click({ Invoke-Busy { New-VpsShortcut } })
    $TT.btnRefreshVps.Add_Click({ Invoke-Busy { Update-VpsList; Update-ClientDefaults } })
    $TT.btnDeleteVps.Add_Click({ Invoke-Busy { Remove-SelectedVps } })
    $TT.btnClientKey.Add_Click({ Invoke-Busy { New-ClientKey } })
    $TT.btnCopyClientKey.Add_Click({
        if ($TT.txtClientKey.Text) { [System.Windows.Clipboard]::SetText($TT.txtClientKey.Text); Write-Log 'Đã copy client key.' }
    })

    $TT.Window.Add_ContentRendered({
        Invoke-Busy {
            Write-Log 'Tailcat Tool sẵn sàng. Bước đầu: bấm "Tải / Cập nhật tailcat" trên cả VPS và PC.'
            Update-Status
            Update-VpsList
            Update-ClientDefaults
        }
    })

    [void]$TT.Window.ShowDialog()
}

# ---------------------------------------------------------------------------
# Kiem tra quyen Admin + STA, roi chay
# ---------------------------------------------------------------------------
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)
$isSTA = [Threading.Thread]::CurrentThread.GetApartmentState() -eq 'STA'

if (-not $isAdmin -or -not $isSTA) {
    $relaunch = $null
    if ($PSCommandPath) {
        $relaunch = "-NoProfile -ExecutionPolicy Bypass -STA -File `"$PSCommandPath`""
    } elseif ($ScriptUrl -notmatch 'leakedby') {
        $relaunch = "-NoProfile -ExecutionPolicy Bypass -STA -Command `"irm '$ScriptUrl' | iex`""
    }
    if ($relaunch) {
        Write-Host 'Đang mở lại Tailcat Tool với quyền Administrator...' -ForegroundColor Yellow
        Start-Process -FilePath powershell.exe -Verb RunAs -ArgumentList $relaunch
    } else {
        Write-Host 'Hãy mở PowerShell bằng "Run as Administrator" rồi chạy lại lệnh.' -ForegroundColor Red
    }
} else {
    Start-TailcatToolUI
}

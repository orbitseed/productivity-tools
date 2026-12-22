@echo off
setlocal
set "DAY_WIDGET=%~f0"
powershell.exe -NoProfile -STA -WindowStyle Hidden -Command "try { $s=[IO.File]::ReadAllText($env:DAY_WIDGET); & ([scriptblock]::Create($s.Substring($s.IndexOf('#BEGIN-WIDGET',300)))) } catch { Add-Type -AssemblyName PresentationFramework; [void][Windows.MessageBox]::Show($_.Exception.Message) }"
exit /b
#BEGIN-WIDGET
$ErrorActionPreference='Stop'
Add-Type -AssemblyName PresentationFramework
$file=Join-Path $env:LOCALAPPDATA 'OrbitDayWidget-v1.xml'
$cfg=@{title='我的倒计时';a=[datetime]::Today;b=[datetime]::Today.AddDays(30);pin=$true}
$first=$true
if(Test-Path $file){
 try{$cfg=Import-Clixml $file;$first=$false}catch{}
}
[xml]$xml=@'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Title="桌面倒计时" Width="294" SizeToContent="Height" WindowStyle="None" ResizeMode="NoResize" AllowsTransparency="True" Background="Transparent" FontFamily="Microsoft YaHei UI" Foreground="#EDF6FC" FontSize="14">
<Window.Resources>
<Style TargetType="Button">
<Setter Property="Foreground" Value="#C1D6E0"/><Setter Property="Background" Value="#253D50"/><Setter Property="Padding" Value="9,5"/><Setter Property="Cursor" Value="Hand"/>
<Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button"><Border Background="{TemplateBinding Background}" CornerRadius="6" Padding="{TemplateBinding Padding}"><ContentPresenter HorizontalAlignment="Center"/></Border><ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter Property="Opacity" Value="0.72"/></Trigger></ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter>
</Style>
<Style TargetType="TextBox"><Setter Property="Padding" Value="5"/><Setter Property="Margin" Value="0,4,0,8"/></Style>
</Window.Resources>
<Border CornerRadius="17" Background="#122638" Padding="18,14" BorderBrush="#365164" BorderThickness="1">
<StackPanel>
<DockPanel Name="bar" Background="Transparent">
<Button Name="quit" DockPanel.Dock="Right" Content="×" ToolTip="退出" Margin="6,0,0,0"/>
<Button Name="edit" DockPanel.Dock="Right" Content="设置"/>
<TextBlock Name="heading" Cursor="SizeAll" VerticalAlignment="Center" FontWeight="Bold" TextTrimming="CharacterEllipsis"/>
</DockPanel>
<StackPanel Name="face" Background="Transparent" Cursor="SizeAll">
<Grid ClipToBounds="True">
<Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
<StackPanel>
<TextBlock Name="phase" Foreground="#AEC6D6" Margin="0,14,0,0"/>
<Viewbox Height="68" StretchDirection="DownOnly" HorizontalAlignment="Left"><TextBlock Name="digits" FontWeight="Bold" FontSize="46" Foreground="#72E6C3"/></Viewbox>
</StackPanel>
<ScrollViewer Name="noteView" Grid.Column="1" Width="124" Height="88" Margin="8,10,0,0" VerticalAlignment="Center" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled" Cursor="Arrow" Visibility="Collapsed">
<TextBlock Name="noteText" TextWrapping="Wrap" FontSize="13" LineHeight="17" Foreground="#D2E4EE" VerticalAlignment="Center"/>
</ScrollViewer>
</Grid>
<Border Background="#31495D" Height="5" CornerRadius="2"><Border Name="fill" HorizontalAlignment="Left" Background="#72E6C3" CornerRadius="2"/></Border>
<TextBlock Name="start" Margin="0,13,0,4" Foreground="#B4CAD8"/>
<TextBlock Name="finish" Margin="0,0,0,3"/>
</StackPanel>
<StackPanel Name="panel" Visibility="Collapsed" Margin="0,12,0,0">
<TextBlock Text="倒计时名称"/><TextBox Name="label" MaxLength="30"/>
<TextBlock Text="开始时间（年-月-日 时:分）"/><TextBox Name="fromBox"/>
<TextBlock Text="截止时间（年-月-日 时:分）"/><TextBox Name="toBox"/>
<TextBlock Text="右侧文字（可换行，留空隐藏）"/>
<TextBox Name="noteBox" AcceptsReturn="True" TextWrapping="Wrap" Height="76" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled"/>
<CheckBox Name="pin" Content="始终置顶" Foreground="White" Margin="0,4,0,10"/>
<StackPanel Orientation="Horizontal"><Button Name="lower" Content="左下角"/><Button Name="upper" Content="右上角" Margin="8,0"/></StackPanel>
<TextBlock Name="notice" Foreground="#FFBD96" TextWrapping="Wrap" Margin="0,6"/>
<Button Name="apply" Content="保存并开始" Background="#72E6C3" Foreground="#122638" Padding="10,8"/>
</StackPanel>
</StackPanel></Border></Window>
'@
$w=[Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xml))
foreach($node in $xml.SelectNodes('//*[@Name]')){Set-Variable -Name $node.GetAttribute('Name') -Value $w.FindName($node.GetAttribute('Name'))}
$fmt='yyyy-MM-dd HH:mm'
function RefreshClock {
 $now=Get-Date
 $heading.Text=$cfg.title
 $start.Text='开始     '+$cfg.a.ToString($fmt)
 $finish.Text='截止     '+$cfg.b.ToString($fmt)
 $fill.Width=256*[math]::Max(0.0,[math]::Min(1.0,($now-$cfg.a).TotalSeconds/($cfg.b-$cfg.a).TotalSeconds))
 $target=$cfg.b
 $phase.Text='距离截止还有'
 if($now -lt $cfg.a){$target=$cfg.a;$phase.Text='距离开始还有'}
 $days=($target.Date-$now.Date).Days
 if($now -ge $target){$phase.Text='倒计时结束';$digits.Text='已到期'}
 elseif($days -gt 0){$digits.Text="$days 天"}
 else{$m=[int][math]::Ceiling(($target-$now).TotalMinutes);$digits.Text=('{0} 小时 {1} 分' -f [math]::Floor($m/60),($m%60))}
}
function PositionWidget {
 $w.UpdateLayout()
 $r=[Windows.SystemParameters]::WorkArea
 if($cfg.corner -eq 'lower'){$w.Left=$r.Left+18;$w.Top=$r.Bottom-$w.ActualHeight-18}
 elseif($cfg.corner -eq 'free'){$w.Left=$cfg.x;$w.Top=$cfg.y}
 else{$w.Left=$r.Right-312;$w.Top=$r.Top+18}
 if($cfg.corner -ne 'free' -or $first){return}
 if($w.Left -lt [Windows.SystemParameters]::VirtualScreenLeft -or $w.Left+294 -gt [Windows.SystemParameters]::VirtualScreenLeft+[Windows.SystemParameters]::VirtualScreenWidth -or $w.Top -lt [Windows.SystemParameters]::VirtualScreenTop -or $w.Top+$w.ActualHeight -gt [Windows.SystemParameters]::VirtualScreenTop+[Windows.SystemParameters]::VirtualScreenHeight){$w.Left=$r.Right-312;$w.Top=$r.Top+18}
}
function StoreWidget {$cfg | Export-Clixml -LiteralPath $file}
function ShowSettings {
 $label.Text=$cfg.title;$fromBox.Text=$cfg.a.ToString($fmt);$toBox.Text=$cfg.b.ToString($fmt)
 $noteBox.Text=[string]$cfg.note
 $pin.IsChecked=$cfg.pin;$notice.Text=''
 $panel.Visibility='Visible';$face.Visibility='Collapsed';$edit.Content='返回';PositionWidget
}
function ShowClock {
 $noteText.Text=[string]$cfg.note
 $noteView.Visibility=if([string]::IsNullOrWhiteSpace($noteText.Text)){'Collapsed'}else{'Visible'}
 $noteView.ScrollToTop()
 $panel.Visibility='Collapsed';$face.Visibility='Visible';$edit.Content='设置';$w.Topmost=$cfg.pin;RefreshClock;PositionWidget
}
$apply.Add_Click({
 try{
 $a=[datetime]::ParseExact($fromBox.Text.Trim(),$fmt,[cultureinfo]::InvariantCulture)
 $b=[datetime]::ParseExact($toBox.Text.Trim(),$fmt,[cultureinfo]::InvariantCulture)
 }catch{$notice.Text='请按示例填写  2027-01-08 09:00';return}
 if($b -le $a){$notice.Text='截止时间需要晚于开始时间';return}
 $cfg.a=$a;$cfg.b=$b;$cfg.title=$label.Text.Trim();if(!$cfg.title){$cfg.title='我的倒计时'}
 $cfg.note=$noteBox.Text
 $cfg.pin=$pin.IsChecked;StoreWidget;ShowClock
})
$edit.Add_Click({if($panel.IsVisible){ShowClock}else{ShowSettings}})
$lower.Add_Click({$cfg.corner='lower';PositionWidget})
$upper.Add_Click({$cfg.corner='upper';PositionWidget})
$quit.Add_Click({$w.Close()})
$drag={if($_.LeftButton -eq 'Pressed'){$w.DragMove();$cfg.corner='free';$cfg.x=$w.Left;$cfg.y=$w.Top;StoreWidget}}
$heading.Add_MouseLeftButtonDown($drag);$face.Add_MouseLeftButtonDown($drag)
$w.Topmost=$cfg.pin
$w.Add_Loaded({if($first){ShowSettings}else{ShowClock}})
$timer=New-Object Windows.Threading.DispatcherTimer
$timer.Interval=[timespan]::FromSeconds(1)
$timer.Add_Tick({RefreshClock});$timer.Start()
[void]$w.ShowDialog()
$timer.Stop()

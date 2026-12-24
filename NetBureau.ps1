param([string]$Bureau, [string]$Local)
if (-not $Bureau) { $Bureau = [Environment]::GetFolderPath('Desktop') }
if (-not $Local)  { $Local = $env:LOCALAPPDATA }

$moi = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $moi.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    try {
        Start-Process powershell -Verb RunAs -ErrorAction Stop -ArgumentList "-NoProfile -ExecutionPolicy Bypass -STA -File `"$PSCommandPath`" -Bureau `"$Bureau`" -Local `"$Local`""
        exit
    } catch { Write-Host 'Sans droits administrateur, certaines icones resteront sur le Bureau.' }
}
$Public = [Environment]::GetFolderPath('CommonDesktopDirectory')

Add-Type -AssemblyName System.Windows.Forms, System.Drawing

$Journal = Join-Path $Local 'RangeBureau'
New-Item -ItemType Directory -Force $Journal | Out-Null
$Shell = New-Object -ComObject WScript.Shell
$MotifJeux = 'steam|epic ?games|epicgames|gog galaxy|gog games|riot|ubisoft|uplay|ea games|ea app|origin games|battle\.net|blizzard|rockstar|minecraft|roblox|xboxgames|\\games\\|\\jeux\\'

function Get-Categorie($f) {
    $ext = $f.Extension.ToLower()
    if ($ext -eq '.lnk') {
        $cible = $Shell.CreateShortcut($f.FullName)
        if ("$($cible.TargetPath) $($cible.Arguments) $($f.BaseName)" -match $MotifJeux) { return 'Jeux' }
        return 'Applications'
    }
    if ($ext -eq '.url') {
        if ((Get-Content -LiteralPath $f.FullName -Raw) -match 'steam://|com\.epicgames|uplay://|origin://|roblox') { return 'Jeux' }
        return 'Liens Internet'
    }
    switch -Regex ($ext) {
        '^\.(pdf|docx?|xlsx?|pptx?|odt|ods|txt|rtf|csv)$' { return 'Documents' }
        '^\.(jpe?g|png|gif|bmp|webp|heic|svg)$'           { return 'Images' }
        '^\.(mp4|mkv|avi|mov|wmv|webm)$'                  { return 'Vidéos' }
        '^\.(mp3|wav|flac|m4a|ogg)$'                      { return 'Musique' }
        '^\.(zip|rar|7z|tar|gz|iso)$'                     { return 'Archives' }
        '^\.(exe|msi)$'                                   { return 'Installateurs' }
        default                                           { return 'Autres' }
    }
}

function Get-Plan {
    Get-ChildItem -LiteralPath $Bureau, $Public -File |
        Where-Object { $_.Name -notmatch 'NetBureau|RangeBureau|Lancer\.bat' -and $_.Name -ne 'desktop.ini' } |
        ForEach-Object { [pscustomobject]@{ Fichier = $_; Dossier = Get-Categorie $_ } }
}

# ---------- Interface ----------
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
  Title="NetBureau" Width="1000" Height="650" MinWidth="820" MinHeight="540" WindowStartupLocation="CenterScreen"
  FontFamily="Segoe UI" FontSize="14" Background="{DynamicResource Fond}" Foreground="{DynamicResource Texte}">
 <Window.Resources>
  <Style TargetType="Button">
   <Setter Property="Foreground" Value="{DynamicResource Texte}"/><Setter Property="Background" Value="{DynamicResource Carte}"/>
   <Setter Property="Cursor" Value="Hand"/><Setter Property="Padding" Value="18,10"/><Setter Property="HorizontalContentAlignment" Value="Center"/>
   <Setter Property="Template"><Setter.Value>
    <ControlTemplate TargetType="Button">
     <Border x:Name="b" CornerRadius="10" Background="{TemplateBinding Background}" Padding="{TemplateBinding Padding}">
      <ContentPresenter HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}" VerticalAlignment="Center"/>
     </Border>
     <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Opacity" Value="0.8"/></Trigger></ControlTemplate.Triggers>
    </ControlTemplate>
   </Setter.Value></Setter>
  </Style>
 </Window.Resources>
 <Grid>
  <Grid.ColumnDefinitions><ColumnDefinition Width="230"/><ColumnDefinition/></Grid.ColumnDefinitions>
  <Border Background="{DynamicResource Menu}">
   <DockPanel Margin="14">
    <StackPanel DockPanel.Dock="Top" Margin="8,10,0,28">
     <TextBlock Text="NetBureau" FontSize="24" FontWeight="Bold"/>
     <TextBlock Text="By Robinbrich" Foreground="{DynamicResource Accent}"/>
    </StackPanel>
    <Button x:Name="NavParam" DockPanel.Dock="Bottom" HorizontalContentAlignment="Left"><StackPanel Orientation="Horizontal"><TextBlock FontFamily="Segoe MDL2 Assets" Text="&#xE713;" Margin="0,3,12,0"/><TextBlock Text="Paramètres"/></StackPanel></Button>
    <StackPanel VerticalAlignment="Top">
     <Button x:Name="NavRange" HorizontalContentAlignment="Left" Margin="0,0,0,6"><StackPanel Orientation="Horizontal"><TextBlock FontFamily="Segoe MDL2 Assets" Text="&#xE8B7;" Margin="0,3,12,0"/><TextBlock Text="Rangement"/></StackPanel></Button>
     <Button x:Name="NavApps" HorizontalContentAlignment="Left"><StackPanel Orientation="Horizontal"><TextBlock FontFamily="Segoe MDL2 Assets" Text="&#xE71D;" Margin="0,3,12,0"/><TextBlock Text="Apps Windows"/></StackPanel></Button>
    </StackPanel>
   </DockPanel>
  </Border>
  <Grid Grid.Column="1" Margin="28,24">
   <DockPanel x:Name="PageRange">
    <DockPanel DockPanel.Dock="Top" Margin="0,0,0,18">
     <Button x:Name="BtnRanger" DockPanel.Dock="Right" Content="Ranger" Background="{DynamicResource Accent}" Foreground="White" FontWeight="SemiBold" Padding="30,10" VerticalAlignment="Center"/>
     <Button x:Name="BtnAnnuler" DockPanel.Dock="Right" Content="Annuler" Margin="0,0,10,0" VerticalAlignment="Center"/>
     <Button x:Name="BtnActu" DockPanel.Dock="Right" Content="Actualiser" Margin="0,0,10,0" VerticalAlignment="Center"/>
     <StackPanel><TextBlock Text="Mon Bureau" FontSize="26" FontWeight="SemiBold"/><TextBlock x:Name="Statut" Opacity="0.65"/></StackPanel>
    </DockPanel>
    <UniformGrid DockPanel.Dock="Top" Rows="1" Margin="0,0,-10,16">
     <Border CornerRadius="14" Background="{DynamicResource Carte}" Padding="18,12" Margin="0,0,10,0"><StackPanel><TextBlock x:Name="NbJeux" FontSize="28" FontWeight="Bold" Foreground="{DynamicResource Accent}"/><TextBlock Text="Jeux"/></StackPanel></Border>
     <Border CornerRadius="14" Background="{DynamicResource Carte}" Padding="18,12" Margin="0,0,10,0"><StackPanel><TextBlock x:Name="NbApps" FontSize="28" FontWeight="Bold" Foreground="{DynamicResource Accent}"/><TextBlock Text="Applications"/></StackPanel></Border>
     <Border CornerRadius="14" Background="{DynamicResource Carte}" Padding="18,12" Margin="0,0,10,0"><StackPanel><TextBlock x:Name="NbAutres" FontSize="28" FontWeight="Bold" Foreground="{DynamicResource Accent}"/><TextBlock Text="Autres fichiers"/></StackPanel></Border>
    </UniformGrid>
    <ScrollViewer VerticalScrollBarVisibility="Auto">
     <ItemsControl x:Name="Fichiers"><ItemsControl.ItemTemplate><DataTemplate>
      <Border CornerRadius="10" Background="{DynamicResource Carte}" Padding="14,10" Margin="0,0,0,6">
       <DockPanel><TextBlock DockPanel.Dock="Right" Text="{Binding Dossier}" Foreground="{DynamicResource Accent}" FontWeight="SemiBold"/><TextBlock Text="{Binding Nom}" TextTrimming="CharacterEllipsis"/></DockPanel>
      </Border>
     </DataTemplate></ItemsControl.ItemTemplate></ItemsControl>
    </ScrollViewer>
   </DockPanel>
   <DockPanel x:Name="PageApps" Visibility="Collapsed">
    <TextBlock DockPanel.Dock="Top" Text="Personnaliser Windows" FontSize="26" FontWeight="SemiBold" Margin="0,0,0,18"/>
    <ScrollViewer VerticalScrollBarVisibility="Auto">
     <ItemsControl x:Name="Applis">
      <ItemsControl.ItemsPanel><ItemsPanelTemplate><WrapPanel/></ItemsPanelTemplate></ItemsControl.ItemsPanel>
      <ItemsControl.ItemTemplate><DataTemplate>
       <Border Width="220" CornerRadius="14" Background="{DynamicResource Carte}" Padding="16" Margin="0,0,12,12">
        <StackPanel><TextBlock Text="{Binding Nom}" FontSize="16" FontWeight="SemiBold"/><TextBlock Text="{Binding Role}" Height="44" Margin="0,4,0,8" TextWrapping="Wrap" Opacity="0.7"/>
         <Button Content="Ouvrir le site" Tag="{Binding Lien}" ToolTip="{Binding Lien}" Background="{DynamicResource Accent}" Foreground="White" Padding="0,8"/></StackPanel>
       </Border>
      </DataTemplate></ItemsControl.ItemTemplate>
     </ItemsControl>
    </ScrollViewer>
   </DockPanel>
   <StackPanel x:Name="PageParam" Visibility="Collapsed">
    <TextBlock Text="Paramètres" FontSize="26" FontWeight="SemiBold" Margin="0,0,0,18"/>
    <TextBlock Text="Couleur" Margin="0,0,0,8"/>
    <StackPanel Orientation="Horizontal" Margin="0,0,0,20"><Button x:Name="Violet" Content="Violet" Margin="0,0,10,0"/><Button x:Name="Bleu" Content="Bleu" Margin="0,0,10,0"/><Button x:Name="Noir" Content="Noir"/></StackPanel>
    <TextBlock Text="Mode" Margin="0,0,0,8"/>
    <StackPanel Orientation="Horizontal"><Button x:Name="Clair" Content="Clair" Margin="0,0,10,0"/><Button x:Name="Sombre" Content="Sombre"/></StackPanel>
   </StackPanel>
  </Grid>
 </Grid>
</Window>
'@
$fen = [Windows.Markup.XamlReader]::Parse($xaml)
function UI($nom) { $fen.FindName($nom) }

# Couleurs : fond, menu, cartes, accent
$Themes = @{
    'Violet Sombre' = '#1F1A2B', '#17121F', '#32294A', '#8B5CF6'
    'Violet Clair'  = '#FAF8FF', '#EDE7FB', '#DDD2F7', '#7C3AED'
    'Bleu Sombre'   = '#172033', '#0F1626', '#25324D', '#3B82F6'
    'Bleu Clair'    = '#F7FAFF', '#E3EDFC', '#CFE0FA', '#2563EB'
    'Noir Sombre'   = '#0E0E0E', '#000000', '#222222', '#5A5A5A'
    'Noir Clair'    = '#FFFFFF', '#EFEFEF', '#DEDEDE', '#111111'
}
$FichierTheme = Join-Path $Journal 'theme.txt'

function Set-Theme($nom) {
    if (-not $nom -or -not $Themes.ContainsKey($nom)) { $nom = 'Bleu Sombre' }
    $script:ThemeActuel = $nom
    $c = $Themes[$nom]
    $texte = if ($nom -like '*Clair') { '#15161A' } else { '#ECEDF2' }
    $valeurs = @{ Fond = $c[0]; Menu = $c[1]; Carte = $c[2]; Accent = $c[3]; Texte = $texte }
    foreach ($cle in $valeurs.Keys) {
        $fen.Resources[$cle] = [Windows.Media.SolidColorBrush]::new([Windows.Media.ColorConverter]::ConvertFromString($valeurs[$cle]))
    }
}

function Show-Apercu {
    $lignes = @(Get-Plan | ForEach-Object { [pscustomobject]@{ Nom = $_.Fichier.Name; Dossier = $_.Dossier } })
    (UI 'Fichiers').ItemsSource = $lignes
    $jeux = @($lignes | Where-Object Dossier -eq 'Jeux').Count
    $appli = @($lignes | Where-Object Dossier -eq 'Applications').Count
    (UI 'NbJeux').Text = "$jeux"; (UI 'NbApps').Text = "$appli"; (UI 'NbAutres').Text = "$($lignes.Count - $jeux - $appli)"
    (UI 'Statut').Text = if ($lignes.Count) { "$($lignes.Count) fichiers à ranger" } else { 'Votre Bureau est rangé.' }
}

function Show-Page($page, $bouton) {
    foreach ($p in 'PageRange', 'PageApps', 'PageParam') { (UI $p).Visibility = if ($p -eq $page) { 'Visible' } else { 'Collapsed' } }
    foreach ($n in 'NavRange', 'NavApps', 'NavParam') {
        $cle = if ($n -eq $bouton) { 'Carte' } else { 'Menu' }
        (UI $n).SetResourceReference([Windows.Controls.Control]::BackgroundProperty, $cle)
    }
}
(UI 'NavRange').Add_Click({ Show-Page 'PageRange' 'NavRange' })
(UI 'NavApps').Add_Click({ Show-Page 'PageApps' 'NavApps' })
(UI 'NavParam').Add_Click({ Show-Page 'PageParam' 'NavParam' })

(UI 'Applis').ItemsSource = @(@(
    @('Rainmeter', 'Widgets sur le Bureau', 'https://www.rainmeter.net'),
    @('Lively Wallpaper', 'Fonds animés (gratuit)', 'https://github.com/rocksdanister/lively'),
    @('Wallpaper Engine', 'Fonds animés (payant, Steam)', 'https://store.steampowered.com/app/431960'),
    @('TranslucentTB', 'Barre des tâches transparente', 'https://github.com/TranslucentTB/TranslucentTB'),
    @('Open-Shell', 'Menu Démarrer classique', 'https://github.com/Open-Shell/Open-Shell-Menu'),
    @('PowerToys', 'Outils Microsoft', 'https://github.com/microsoft/PowerToys'),
    @('Windhawk', 'Modifications de Windows', 'https://windhawk.net'),
    @('Nilesoft Shell', 'Menu du clic droit', 'https://nilesoft.org'),
    @('Auto Dark Mode', 'Thème clair ou sombre automatique', 'https://github.com/AutoDarkMode/Windows-Auto-Night-Mode'),
    @('EarTrumpet', 'Volume par application', 'https://eartrumpet.app'),
    @('Flow Launcher', 'Recherche rapide', 'https://www.flowlauncher.com'),
    @('Stardock Fences', 'Zones sur le Bureau (payant)', 'https://www.stardock.com/products/fences/')
) | ForEach-Object { [pscustomobject]@{ Nom = $_[0]; Role = $_[1]; Lien = $_[2] } })
(UI 'Applis').AddHandler([Windows.Controls.Button]::ClickEvent, [Windows.RoutedEventHandler]{
    param($source, $e)
    # explorer.exe ouvre le navigateur sans les droits administrateur
    Start-Process explorer.exe $e.OriginalSource.Tag
})

foreach ($nom in 'Violet', 'Bleu', 'Noir', 'Clair', 'Sombre') {
    (UI $nom).Add_Click({
        $couleur, $mode = $script:ThemeActuel -split ' '
        if ($this.Name -in 'Clair', 'Sombre') { $mode = $this.Name } else { $couleur = $this.Name }
        Set-Theme "$couleur $mode"
        Set-Content -LiteralPath $FichierTheme -Value $script:ThemeActuel
    })
}
(UI 'BtnActu').Add_Click({ Show-Apercu })
(UI 'BtnRanger').Add_Click({
    $plan = @(Get-Plan)
    if ($plan.Count -eq 0) { [void][Windows.MessageBox]::Show('Rien à ranger.'); return }
    if ([Windows.MessageBox]::Show("Ranger $($plan.Count) fichiers ?", 'NetBureau', 'YesNo') -ne 'Yes') { return }
    $fait = @(); $rates = 0
    foreach ($p in $plan) {
        try {
            $dir = Join-Path $Bureau $p.Dossier
            New-Item -ItemType Directory -Force $dir -ErrorAction Stop | Out-Null
            $dest = Join-Path $dir $p.Fichier.Name; $n = 2
            while (Test-Path -LiteralPath $dest) {
                $dest = Join-Path $dir "$($p.Fichier.BaseName) ($n)$($p.Fichier.Extension)"; $n++
            }
            Move-Item -LiteralPath $p.Fichier.FullName -Destination $dest -ErrorAction Stop
            $fait += [pscustomobject]@{ Avant = $p.Fichier.FullName; Apres = $dest }
        } catch { $rates++ }
    }
    if ($fait) { $fait | Export-Csv (Join-Path $Journal "$(Get-Date -Format yyyyMMdd-HHmmss-fff).csv") -NoTypeInformation -Encoding UTF8 }
    Show-Apercu
    [void][Windows.MessageBox]::Show("$($fait.Count) fichiers rangés, $rates non déplacés.")
})
(UI 'BtnAnnuler').Add_Click({
    $dernier = Get-ChildItem $Journal -Filter *.csv | Sort-Object Name | Select-Object -Last 1
    if (-not $dernier) { [void][Windows.MessageBox]::Show('Rien à annuler.'); return }
    $reste = @()
    foreach ($l in Import-Csv $dernier.FullName) {
        if (-not (Test-Path -LiteralPath $l.Apres)) { continue }
        if (Test-Path -LiteralPath $l.Avant) { $reste += $l; continue }
        try { Move-Item -LiteralPath $l.Apres -Destination $l.Avant -ErrorAction Stop } catch { $reste += $l }
    }
    if ($reste) { $reste | Export-Csv $dernier.FullName -NoTypeInformation -Encoding UTF8 } else { Remove-Item $dernier.FullName }
    Show-Apercu
    [void][Windows.MessageBox]::Show("Annulation terminée. $($reste.Count) fichiers non restaurés.")
})

Set-Theme (Get-Content -LiteralPath $FichierTheme -ErrorAction SilentlyContinue)
Show-Page 'PageRange' 'NavRange'
Show-Apercu
[void]$fen.ShowDialog()

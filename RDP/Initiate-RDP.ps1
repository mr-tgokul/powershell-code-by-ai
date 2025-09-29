Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Storage paths
$rdpDataFile = [System.IO.Path]::Combine([Environment]::GetFolderPath("MyDocuments"), "RDP_Servers.json")

# Load saved servers
$rdpData = @{}
if (Test-Path $rdpDataFile) {
    $rdpData = Get-Content $rdpDataFile | ConvertFrom-Json
}

# Helper: Save servers
function Save-RdpData {
    $rdpData | ConvertTo-Json | Set-Content -Path $rdpDataFile
}

# Helper: Refresh server list in dropdown
function Refresh-ServerList {
    $comboServer.Items.Clear()
    # Favorites at top
    $fav = $rdpData.Keys | Where-Object { $rdpData[$_].Favorite -eq $true }
    $others = $rdpData.Keys | Where-Object { $rdpData[$_].Favorite -ne $true }
    $comboServer.Items.AddRange(@($fav + $others))
}

# Main form
$form = New-Object System.Windows.Forms.Form
$form.Text = "RDP Connection Tool"
$form.Size = New-Object System.Drawing.Size(520,550)
$form.StartPosition = "CenterScreen"
$form.BackColor = "WhiteSmoke"

# Server label
$labelServer = New-Object System.Windows.Forms.Label
$labelServer.Text = "Select or Enter Server:"
$labelServer.Location = New-Object System.Drawing.Point(20,30)
$form.Controls.Add($labelServer)

# Server dropdown
$comboServer = New-Object System.Windows.Forms.ComboBox
$comboServer.Location = New-Object System.Drawing.Point(210,30)
$comboServer.Size = New-Object System.Drawing.Size(250,20)
$comboServer.DropDownStyle = "DropDown"
$comboServer.AutoCompleteMode = "SuggestAppend"
$comboServer.AutoCompleteSource = "ListItems"
$form.Controls.Add($comboServer)

# Refresh server list
Refresh-ServerList

# Manage Servers button
$buttonManage = New-Object System.Windows.Forms.Button
$buttonManage.Text = "Manage Servers"
$buttonManage.Location = New-Object System.Drawing.Point(210,60)
$buttonManage.Size = New-Object System.Drawing.Size(250,25)
$form.Controls.Add($buttonManage)

# Username
$labelUser = New-Object System.Windows.Forms.Label
$labelUser.Text = "Username:"
$labelUser.Location = New-Object System.Drawing.Point(20,100)
$form.Controls.Add($labelUser)

$textBoxUser = New-Object System.Windows.Forms.TextBox
$textBoxUser.Location = New-Object System.Drawing.Point(210,100)
$textBoxUser.Size = New-Object System.Drawing.Size(250,20)
$form.Controls.Add($textBoxUser)

# Password
$labelPass = New-Object System.Windows.Forms.Label
$labelPass.Text = "Password:"
$labelPass.Location = New-Object System.Drawing.Point(20,140)
$form.Controls.Add($labelPass)

$textBoxPass = New-Object System.Windows.Forms.MaskedTextBox
$textBoxPass.Location = New-Object System.Drawing.Point(210,140)
$textBoxPass.Size = New-Object System.Drawing.Size(250,20)
$textBoxPass.PasswordChar = '*'
$form.Controls.Add($textBoxPass)

# Notes
$labelNotes = New-Object System.Windows.Forms.Label
$labelNotes.Text = "Notes (Description):"
$labelNotes.Location = New-Object System.Drawing.Point(20,180)
$form.Controls.Add($labelNotes)

$textBoxNotes = New-Object System.Windows.Forms.TextBox
$textBoxNotes.Location = New-Object System.Drawing.Point(210,180)
$textBoxNotes.Size = New-Object System.Drawing.Size(250,40)
$textBoxNotes.Multiline = $true
$form.Controls.Add($textBoxNotes)

# Checkboxes
$chkSave = New-Object System.Windows.Forms.CheckBox
$chkSave.Text = "Save credentials"
$chkSave.Location = New-Object System.Drawing.Point(210,230)
$form.Controls.Add($chkSave)

$chkFullScreen = New-Object System.Windows.Forms.CheckBox
$chkFullScreen.Text = "Full Screen"
$chkFullScreen.Location = New-Object System.Drawing.Point(210,255)
$form.Controls.Add($chkFullScreen)

$chkReconnect = New-Object System.Windows.Forms.CheckBox
$chkReconnect.Text = "Auto-reconnect"
$chkReconnect.Location = New-Object System.Drawing.Point(320,255)
$form.Controls.Add($chkReconnect)

$chkFavorite = New-Object System.Windows.Forms.CheckBox
$chkFavorite.Text = "Mark as Favorite ⭐"
$chkFavorite.Location = New-Object System.Drawing.Point(210,280)
$form.Controls.Add($chkFavorite)

$chkDark = New-Object System.Windows.Forms.CheckBox
$chkDark.Text = "Dark Mode 🌙"
$chkDark.Location = New-Object System.Drawing.Point(210,305)
$form.Controls.Add($chkDark)

# Status
$labelStatus = New-Object System.Windows.Forms.Label
$labelStatus.Text = "Status: Not Checked"
$labelStatus.Location = New-Object System.Drawing.Point(20,340)
$labelStatus.Size = New-Object System.Drawing.Size(440,20)
$form.Controls.Add($labelStatus)

# Buttons
$buttonCheck = New-Object System.Windows.Forms.Button
$buttonCheck.Text = "Check Connectivity"
$buttonCheck.Location = New-Object System.Drawing.Point(20,370)
$buttonCheck.Size = New-Object System.Drawing.Size(200,30)
$form.Controls.Add($buttonCheck)

$buttonPing = New-Object System.Windows.Forms.Button
$buttonPing.Text = "Continuous Ping"
$buttonPing.Location = New-Object System.Drawing.Point(230,370)
$buttonPing.Size = New-Object System.Drawing.Size(200,30)
$form.Controls.Add($buttonPing)

$buttonRDP = New-Object System.Windows.Forms.Button
$buttonRDP.Text = "Start RDP"
$buttonRDP.Location = New-Object System.Drawing.Point(20,420)
$buttonRDP.Size = New-Object System.Drawing.Size(200,40)
$buttonRDP.BackColor = "LightGreen"
$buttonRDP.Enabled = $false
$form.Controls.Add($buttonRDP)

$buttonExport = New-Object System.Windows.Forms.Button
$buttonExport.Text = "Export Servers"
$buttonExport.Location = New-Object System.Drawing.Point(230,420)
$buttonExport.Size = New-Object System.Drawing.Size(95,40)
$form.Controls.Add($buttonExport)

$buttonImport = New-Object System.Windows.Forms.Button
$buttonImport.Text = "Import Servers"
$buttonImport.Location = New-Object System.Drawing.Point(335,420)
$buttonImport.Size = New-Object System.Drawing.Size(95,40)
$form.Controls.Add($buttonImport)

# --- Events ---

# Dark Mode toggle
$chkDark.Add_CheckedChanged({
    if ($chkDark.Checked) {
        $form.BackColor = "DimGray"
        $labelStatus.ForeColor = "White"
    } else {
        $form.BackColor = "WhiteSmoke"
        $labelStatus.ForeColor = "Black"
    }
})

# Server selection auto-fill
$comboServer.Add_SelectedIndexChanged({
    $server = $comboServer.Text.Trim()
    if ($rdpData.ContainsKey($server)) {
        $entry = $rdpData[$server]
        $textBoxUser.Text = $entry.User
        $textBoxNotes.Text = $entry.Notes
        $chkFavorite.Checked = $entry.Favorite
        if ($entry.Password) {
            $textBoxPass.Text = (ConvertTo-SecureString $entry.Password | ConvertFrom-SecureString -AsPlainText)
        }
    }
})

# Connectivity check
$buttonCheck.Add_Click({
    $server = $comboServer.Text.Trim()
    if (-not $server) { return }
    $labelStatus.Text = "Pinging $server ..."
    if (Test-Connection -ComputerName $server -Count 1 -Quiet) {
        $labelStatus.Text = "$server is reachable ✅"
        $labelStatus.ForeColor = "Green"
        $buttonRDP.Enabled = $true
    } else {
        $labelStatus.Text = "$server not reachable ❌"
        $labelStatus.ForeColor = "Red"
        $buttonRDP.Enabled = $false
    }
})

# Continuous Ping
$buttonPing.Add_Click({
    $server = $comboServer.Text.Trim()
    if (-not $server) { return }
    Start-Process powershell.exe "-NoExit -Command ping $server -t"
})

# Start RDP
$buttonRDP.Add_Click({
    $server = $comboServer.Text.Trim()
    $user   = $textBoxUser.Text.Trim()
    $pass   = $textBoxPass.Text
    $notes  = $textBoxNotes.Text
    $fav    = $chkFavorite.Checked
    $useCreds = $false

    if ($user -and $pass) {
        cmdkey /generic:$server /user:$user /pass:$pass | Out-Null
        $useCreds = $true
    }

    # Save server entry
    $entry = @{
        User     = $user
        Password = if ($chkSave.Checked -and $pass) { ConvertTo-SecureString $pass -AsPlainText -Force | ConvertFrom-SecureString } else { $null }
        Notes    = $notes
        Favorite = $fav
    }
    $rdpData[$server] = $entry
    Save-RdpData
    Refresh-ServerList

    # RDP args
    $args = "/v:$server"
    if ($chkFullScreen.Checked) { $args += " /f" }
    if ($chkReconnect.Checked) { $args += " /admin /autoreconnect" }

    $proc = Start-Process "mstsc.exe" $args -PassThru

    if ($useCreds) {
        Start-Job -ScriptBlock {
            param($p,$s) 
            $p.WaitForExit()
            cmdkey /delete:$s | Out-Null
        } -ArgumentList $proc,$server | Out-Null
    }
})

# Manage Servers
$buttonManage.Add_Click({
    $manage = New-Object System.Windows.Forms.Form
    $manage.Text = "Manage Servers"
    $manage.Size = New-Object System.Drawing.Size(350,350)

    $listBox = New-Object System.Windows.Forms.ListBox
    $listBox.Location = New-Object System.Drawing.Point(20,20)
    $listBox.Size = New-Object System.Drawing.Size(280,200)
    $listBox.Items.AddRange($rdpData.Keys)
    $manage.Controls.Add($listBox)

    $btnRemove = New-Object System.Windows.Forms.Button
    $btnRemove.Text = "Remove"
    $btnRemove.Location = New-Object System.Drawing.Point(20,240)
    $btnRemove.Size = New-Object System.Drawing.Size(120,30)
    $manage.Controls.Add($btnRemove)

    $btnClose = New-Object System.Windows.Forms.Button
    $btnClose.Text = "Close"
    $btnClose.Location = New-Object System.Drawing.Point(180,240)
    $btnClose.Size = New-Object System.Drawing.Size(120,30)
    $manage.Controls.Add($btnClose)

    $btnRemove.Add_Click({
        if ($listBox.SelectedItem) {
            $rdpData.Remove($listBox.SelectedItem)
            Save-RdpData
            Refresh-ServerList
            $listBox.Items.Remove($listBox.SelectedItem)
        }
    })

    $btnClose.Add_Click({ $manage.Close() })
    $manage.ShowDialog()
})

# Export
$buttonExport.Add_Click({
    $saveDialog = New-Object System.Windows.Forms.SaveFileDialog
    $saveDialog.Filter = "JSON files|*.json"
    if ($saveDialog.ShowDialog() -eq "OK") {
        $rdpData | ConvertTo-Json | Set-Content $saveDialog.FileName
    }
})

# Import
$buttonImport.Add_Click({
    $openDialog = New-Object System.Windows.Forms.OpenFileDialog
    $openDialog.Filter = "JSON files|*.json"
    if ($openDialog.ShowDialog() -eq "OK") {
        $imported = Get-Content $openDialog.FileName | ConvertFrom-Json
        foreach ($k in $imported.PSObject.Properties.Name) {
            $rdpData[$k] = $imported[$k]
        }
        Save-RdpData
        Refresh-ServerList
    }
})

# Run form
[void]$form.ShowDialog()

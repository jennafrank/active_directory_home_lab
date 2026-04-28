# PowerShell Automation — Generate-ADUsers.ps1

Documentation for the bulk user creation script used to populate the Active Directory lab with 1,000 user accounts.

---

## What the Script Does

`Generate-ADUsers.ps1` automates the entire user provisioning workflow that a sysadmin would otherwise do by hand — one account at a time. It:

1. Creates the `_USERS` Organizational Unit if it doesn't already exist
2. Reads from arrays of 200+ diverse first and last names
3. Randomly combines them to generate 1,000 unique display names
4. Derives a username from each: **first initial + last name** (e.g., `jfrank`)
5. Creates the AD account with a standard default password
6. Places every account in `_USERS`
7. Reports progress live and prints a summary on completion
8. Handles duplicate usernames gracefully — skips, logs, and continues

---

## How It Generates 1,000 Users

```
┌─────────────────────────────────────────────────────────────────┐
│                      NAME GENERATION FLOW                       │
│                                                                 │
│  $firstNames (200+ entries)    $lastNames (200+ entries)       │
│       │                               │                         │
│       └──────────────┬────────────────┘                        │
│                      │                                          │
│              Get-Random selects one from each array             │
│                      │                                          │
│          ┌───────────▼────────────┐                            │
│          │   "Maria"  "Gonzalez"  │                            │
│          └───────────┬────────────┘                            │
│                      │                                          │
│          Username: m + gonzalez = "mgonzalez"                  │
│          Display:  "Maria Gonzalez"                             │
│          Password: "Cyberlab123!" (SecureString)                │
│          OU:       "OU=_USERS,DC=mydomain,DC=com"              │
│                      │                                          │
│              New-ADUser cmdlet                                  │
│                      │                                          │
│         ┌────────────▼───────────────────┐                     │
│         │  SUCCESS → counter++           │                      │
│         │  DUPLICATE → skip, log         │                      │
│         │  OTHER ERROR → skip, log       │                      │
│         └────────────────────────────────┘                      │
└─────────────────────────────────────────────────────────────────┘
```

The script runs this loop 1,000 times. Because random combination is used across large arrays, collision probability is low — but the error handler catches any duplicates without crashing the run.

---

## Key PowerShell Concepts Demonstrated

### Module Import
```powershell
Import-Module ActiveDirectory
```
Loads the Active Directory module (available on domain controllers). All `*-AD*` cmdlets depend on this.

### SecureString Password
```powershell
$password = ConvertTo-SecureString $PASSWORD_FOR_USERS -AsPlainText -Force
```
`New-ADUser` requires passwords as `SecureString`, not plain text. `ConvertTo-SecureString` with `-AsPlainText -Force` handles the conversion.

### Creating an OU
```powershell
New-ADOrganizationalUnit -Name "_USERS" -ProtectedFromAccidentalDeletion $false
```
Creates the target OU. `-ProtectedFromAccidentalDeletion $false` makes lab cleanup easier (allows `Remove-ADOrganizationalUnit` without unlocking).

### New-ADUser
```powershell
New-ADUser `
    -AccountPassword      $password `
    -GivenName            $firstName `
    -Surname              $lastName `
    -DisplayName          $displayName `
    -Name                 $username `
    -SamAccountName       $username `
    -UserPrincipalName    "$username@$DOMAIN" `
    -Path                 $TARGET_OU `
    -Description          "Generated lab user" `
    -PasswordNeverExpires $true `
    -Enabled              $true
```
Creates a fully configured user object. `SamAccountName` is the pre-Windows 2000 logon name (what users type at `DOMAIN\username`). `UserPrincipalName` is the UPN format (`user@domain.com`).

### Error Handling
```powershell
try {
    New-ADUser ...
    $createdCount++
} catch [Microsoft.ActiveDirectory.Management.ADIdentityAlreadyExistsException] {
    $skippedCount++
    Write-Host "  [SKIP] $username already exists" -ForegroundColor Yellow
} catch {
    $skippedCount++
    Write-Host "  [ERROR] $username — $($_.Exception.Message)" -ForegroundColor Red
}
```
Typed exception catching distinguishes between duplicate accounts (expected, common) and unexpected errors. Both are handled without stopping the loop.

### Progress Output
```powershell
Write-Host "Creating user $($i + 1)/$TARGET_COUNT — " -NoNewline
Write-Host $username -ForegroundColor Cyan
```
`-NoNewline` allows the counter and username to appear on the same line. `-ForegroundColor` makes usernames visually distinct in the console.

### Summary Block
```powershell
Write-Host "`n=============================" -ForegroundColor Green
Write-Host " COMPLETE" -ForegroundColor Green
Write-Host " Users created: $createdCount"
Write-Host " Duplicates skipped: $skippedCount"
Write-Host "=============================" -ForegroundColor Green
```

---

## Running the Script

### Prerequisites

- Must be run on the **Domain Controller**
- Must be executed as **Domain Admin** (or equivalent)
- PowerShell execution policy must allow script execution:
  ```powershell
  Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
  ```

### Execution

```powershell
# Navigate to the script location
cd C:\Scripts

# Run the script
.\Generate-ADUsers.ps1
```

### Expected Output

```
==============================
 ACTIVE DIRECTORY USER GENERATOR
 Author: Jenna Frank
 Target: 1000 users in _USERS OU
==============================

[+] OU '_USERS' created successfully.

Creating user 1/1000 — jsmith
Creating user 2/1000 — mjohnson
Creating user 3/1000 — awilliams
Creating user 4/1000 — dbrown
...
  [SKIP] jsmith already exists
...
Creating user 1000/1000 — knakamura

=============================
 COMPLETE
 Users created:          994
 Duplicates skipped:       6
=============================
```

### Verifying the Results

After the script runs, confirm in Active Directory Users and Computers:

```powershell
# Count users in _USERS OU
(Get-ADUser -Filter * -SearchBase "OU=_USERS,DC=mydomain,DC=com").Count

# List first 10 users
Get-ADUser -Filter * -SearchBase "OU=_USERS,DC=mydomain,DC=com" |
    Select-Object Name, SamAccountName |
    Sort-Object Name |
    Select-Object -First 10
```

---

## Extending the Script

To adapt this script for different lab scenarios:

| Change | How |
|---|---|
| Different domain | Update `$DOMAIN` variable |
| Different OU | Update `$TARGET_OU` |
| Different password | Update `$PASSWORD_FOR_USERS` |
| Different user count | Update `$TARGET_COUNT` |
| Add users to a group | Add `Add-ADGroupMember` after `New-ADUser` |
| Set department/title | Add `-Department` and `-Title` to `New-ADUser` |
| Generate from a CSV | Replace random selection with `Import-Csv` |

---

## Why This Matters

Bulk user provisioning with PowerShell is not a lab trick — it's daily enterprise IT work. HR systems push CSV exports; sysadmins run scripts to onboard 50 new hires at once. Understanding how this works is foundational for:

- **Sysadmin / IT roles:** This is how real provisioning works at scale
- **Security roles:** PowerShell + AD access is the gold standard for attackers post-compromise; understanding the tools means understanding the threat
- **BloodHound / AD enumeration:** Every user object created here would appear in an AD enumeration; running this lab shows you exactly what attackers are mapping

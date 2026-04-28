# ==============================================================================
# Script Name:  Generate-ADUsers.ps1
# Author:       Jenna Frank
# Purpose:      Bulk-generate 1,000 Active Directory user accounts for lab use
# Version:      1.0
#
# Description:
#   Reads from arrays of diverse first and last names, randomly combines them
#   to produce unique display names, derives usernames in firstInitialLastName
#   format, and creates each account in the _USERS Organizational Unit.
#   Handles duplicates gracefully and prints a live progress counter.
#
# Usage:
#   .\Generate-ADUsers.ps1
#
# Prerequisites:
#   - Must be run on the Domain Controller
#   - Must be run as Domain Admin (or equivalent)
#   - ActiveDirectory PowerShell module must be available
#   - Execution policy must permit script execution:
#       Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
#
# Output:
#   - 1,000 user accounts in OU=_USERS,DC=mydomain,DC=com
#   - Live progress output to console
#   - Summary of created vs. skipped accounts
# ==============================================================================


# ------------------------------------------------------------------------------
# CONFIGURATION — edit these values to match your lab environment
# ------------------------------------------------------------------------------

$PASSWORD_FOR_USERS = "Cyberlab123!"        # Default password for all generated users
$TARGET_COUNT       = 1000                  # Number of user accounts to create
$DOMAIN             = "mydomain.com"        # Your domain's FQDN
$TARGET_OU          = "OU=_USERS,DC=mydomain,DC=com"   # OU path for generated users
$OU_NAME            = "_USERS"              # Short OU name (used for creation check)


# ------------------------------------------------------------------------------
# NAME ARRAYS — 200+ first names and 200+ last names from diverse backgrounds
# American, Hispanic, Asian, African, European, Middle Eastern
# ------------------------------------------------------------------------------

$firstNames = @(
    # American — male
    "James", "Robert", "Michael", "William", "David", "Richard", "Joseph",
    "Charles", "Thomas", "Christopher", "Daniel", "Matthew", "Anthony", "Mark",
    "Donald", "Steven", "Paul", "Andrew", "Joshua", "Kenneth", "Kevin", "Brian",
    "George", "Timothy", "Ronald", "Edward", "Jason", "Jeffrey", "Ryan", "Jacob",
    "Gary", "Nicholas", "Eric", "Jonathan", "Stephen", "Larry", "Justin", "Scott",
    "Brandon", "Benjamin", "Samuel", "Raymond", "Gregory", "Frank", "Alexander",
    "Patrick", "Jack", "Dennis", "Jerry", "Tyler", "Aaron", "Adam", "Henry",
    "Nathan", "Douglas", "Zachary", "Peter", "Kyle", "Walter", "Arthur", "Noah",
    "Lawrence", "Jesse", "Bryan", "Billy", "Jordan", "Albert", "Dylan", "Bruce",
    "Vincent", "Russell", "Elijah", "Philip", "Harry", "Craig", "Johnny", "Wayne",

    # American — female
    "Mary", "Patricia", "Jennifer", "Linda", "Barbara", "Elizabeth", "Susan",
    "Jessica", "Sarah", "Karen", "Lisa", "Nancy", "Betty", "Margaret", "Sandra",
    "Ashley", "Dorothy", "Kimberly", "Emily", "Donna", "Michelle", "Carol",
    "Amanda", "Melissa", "Deborah", "Stephanie", "Rebecca", "Sharon", "Laura",
    "Cynthia", "Kathleen", "Amy", "Angela", "Anna", "Brenda", "Pamela", "Emma",
    "Nicole", "Helen", "Samantha", "Katherine", "Christine", "Rachel", "Carolyn",
    "Janet", "Catherine", "Heather", "Diane", "Julie", "Joyce", "Victoria",
    "Lauren", "Kelly", "Christina", "Joan", "Evelyn", "Judith", "Olivia", "Megan",
    "Cheryl", "Martha", "Frances", "Danielle", "Brittany", "Denise", "Abigail",
    "Madison", "Grace", "Hannah", "Amber", "Natalie", "Tiffany", "Crystal",

    # Hispanic
    "Carlos", "Miguel", "Luis", "Jorge", "Antonio", "Manuel", "Pedro", "Ricardo",
    "Roberto", "Alejandro", "Fernando", "Diego", "Eduardo", "Gabriel", "Adrian",
    "Ramon", "Sebastian", "Rodrigo", "Andres", "Javier", "Sergio", "Hector",
    "Gustavo", "Raul", "Ivan", "Maria", "Ana", "Rosa", "Carmen", "Isabella",
    "Valentina", "Sofia", "Camila", "Catalina", "Gabriela", "Fernanda", "Daniela",
    "Lucia", "Elena", "Paola", "Mariana", "Veronica", "Patricia", "Claudia",
    "Alejandra", "Natalia", "Andrea", "Monica", "Adriana",

    # East Asian
    "Wei", "Kai", "Jun", "Ming", "Jia", "Xin", "Bo", "Fang", "Lei", "Tao",
    "Yuki", "Kenji", "Akira", "Hiroshi", "Takashi", "Daisuke", "Kazuki", "Ryo",
    "Haruki", "Naoki", "Yuna", "Sakura", "Aiko", "Hana", "Misaki", "Yui", "Rin",
    "Ji", "Hyun", "Min", "Soo", "Young", "Jin", "Joon", "Sung", "Hye", "Eun",

    # South Asian
    "Raj", "Arjun", "Aditya", "Vikram", "Rohan", "Nikhil", "Sanjay", "Amit",
    "Rahul", "Priya", "Ananya", "Deepa", "Kavya", "Pooja", "Divya", "Shreya",
    "Neha", "Riya", "Ishaan", "Kiran", "Nisha", "Sunita", "Meera", "Anjali",
    "Ravi", "Suresh", "Prakash", "Vivek", "Gaurav", "Aarav",

    # Southeast Asian
    "Anh", "Minh", "Duc", "Linh", "Phuong", "Thanh", "Tuan", "Long", "Hoa",
    "Lan", "Bao", "Quang", "Khoa", "Thi", "Ngoc", "Manh", "Yen", "Van",

    # African
    "Kwame", "Kofi", "Kojo", "Yaw", "Ama", "Abena", "Akosua", "Efua",
    "Adebayo", "Chidi", "Emeka", "Obi", "Seun", "Temi", "Bola", "Dayo",
    "Amara", "Ibrahim", "Moussa", "Fatou", "Mamadou", "Oumar", "Seydou",
    "Ngozi", "Chukwu", "Obinna", "Ifeanyi", "Chioma", "Adaeze", "Ifeoma",

    # European
    "Lars", "Sven", "Erik", "Bjorn", "Ingrid", "Astrid", "Klaus", "Hans",
    "Friedrich", "Helga", "Ingeborg", "Pierre", "Jacques", "Francois", "Amelie",
    "Lucas", "Maximilian", "Luca", "Marco", "Giulia", "Francesca", "Elena",
    "Irina", "Natasha", "Dmitri", "Pavel", "Alexei", "Katarina", "Miroslav",
    "Zuzana", "Tomas", "Jakub", "Marek", "Petra", "Lukas", "Jan", "Filip",

    # Middle Eastern
    "Mohammed", "Ahmed", "Ali", "Omar", "Youssef", "Khalid", "Tariq", "Samir",
    "Jamal", "Karim", "Fadi", "Samer", "Rami", "Hasan", "Bilal", "Layla",
    "Nour", "Yasmin", "Hana", "Rania", "Leila", "Hiba", "Zara", "Dina",
    "Mona", "Samira", "Nadia", "Sana", "Rana", "Lina"
)


$lastNames = @(
    # American
    "Smith", "Johnson", "Williams", "Brown", "Jones", "Miller", "Davis", "Wilson",
    "Anderson", "Thomas", "Taylor", "Moore", "Jackson", "Martin", "Lee", "Thompson",
    "White", "Harris", "Clark", "Lewis", "Robinson", "Walker", "Young", "Allen",
    "King", "Wright", "Scott", "Hill", "Green", "Adams", "Nelson", "Baker", "Hall",
    "Campbell", "Mitchell", "Carter", "Roberts", "Turner", "Phillips", "Evans",
    "Parker", "Collins", "Edwards", "Stewart", "Morris", "Reed", "Cook", "Rogers",
    "Morgan", "Peterson", "Cooper", "Bailey", "Bennett", "Fisher", "Hayes", "Foster",
    "Simmons", "Bryant", "Alexander", "Griffin", "Long", "Price", "Butler", "Barnes",
    "Ross", "Henderson", "Coleman", "Jenkins", "Perry", "Powell", "Patterson",
    "Hughes", "Flores", "Washington", "Kelly", "Howard", "Ward", "Cox", "Diaz",

    # Hispanic
    "Garcia", "Rodriguez", "Martinez", "Hernandez", "Lopez", "Gonzalez", "Perez",
    "Sanchez", "Ramirez", "Torres", "Rivera", "Gomez", "Reyes", "Morales", "Jimenez",
    "Vargas", "Cruz", "Ortiz", "Gutierrez", "Chavez", "Ramos", "Aguilar", "Medina",
    "Romero", "Castillo", "Soto", "Alvarez", "Herrera", "Vega", "Castro", "Delgado",
    "Mendoza", "Ruiz", "Salazar", "Moreno", "Rios", "Fuentes", "Molina", "Guerrero",
    "Munoz", "Mendez", "Nunez", "Serrano", "Pena", "Rojas", "Valencia", "Campos",

    # East Asian
    "Chen", "Wang", "Zhang", "Liu", "Li", "Yang", "Huang", "Zhao", "Wu", "Zhou",
    "Sun", "Ma", "Zhu", "Hu", "Lin", "Guo", "He", "Gao", "Zheng", "Xie", "Luo",
    "Tang", "Han", "Feng", "Sato", "Suzuki", "Takahashi", "Tanaka", "Watanabe",
    "Ito", "Yamamoto", "Nakamura", "Kobayashi", "Kato", "Yoshida", "Yamada",
    "Sasaki", "Yamaguchi", "Inoue", "Kimura", "Hayashi", "Shimizu", "Park", "Kim",
    "Choi", "Jung", "Cho", "Yoon", "Jang", "Lim", "Oh", "Han", "Kwon", "Shin",

    # South / Southeast Asian
    "Patel", "Shah", "Sharma", "Singh", "Kumar", "Gupta", "Mehta", "Joshi",
    "Desai", "Nair", "Pillai", "Iyer", "Menon", "Krishnan", "Rao", "Reddy",
    "Chowdhury", "Bose", "Mukherjee", "Chatterjee", "Ghosh", "Banerjee",
    "Nguyen", "Tran", "Le", "Pham", "Hoang", "Phan", "Vu", "Dang", "Bui",
    "Do", "Ho", "Ngo", "Dinh", "Luong", "Duong", "Ly", "Truong",

    # African
    "Okafor", "Adeyemi", "Mensah", "Owusu", "Asante", "Boateng", "Amoah",
    "Quartey", "Osei", "Agyei", "Amponsah", "Diallo", "Toure", "Traore",
    "Coulibaly", "Kone", "Diarra", "Keita", "Camara", "Sylla", "Bah",
    "Adekunle", "Okonkwo", "Nwosu", "Eze", "Igwe", "Chukwu", "Obiora",
    "Nwachukwu", "Ugwu", "Obi", "Nkem", "Ibe", "Agu", "Ezeilo",
    "Mwangi", "Ochieng", "Kamau", "Njoroge", "Mutua", "Wanjiku", "Gitau",
    "Banda", "Phiri", "Dlamini", "Nkosi", "Zulu", "Mokoena", "Khumalo",

    # European
    "Mueller", "Schmidt", "Fischer", "Weber", "Bauer", "Koch", "Wagner",
    "Becker", "Schulz", "Zimmermann", "Krause", "Lehmann", "Kowalski", "Nowak",
    "Wojciechowski", "Kaminski", "Lewandowski", "Wisnicki", "Jankowski",
    "Bernard", "Dubois", "Petit", "Durand", "Leroy", "Moreau", "Simon",
    "Laurent", "Lefebvre", "Garnier", "Ferrari", "Russo", "Esposito", "Romano",
    "Colombo", "Ricci", "Greco", "Bruno", "Fontana", "Rizzo", "Conti",
    "Ivanov", "Petrov", "Smirnov", "Popov", "Kuznetsov", "Sokolov", "Volkov",
    "Novak", "Dvorak", "Cerny", "Blaha", "Horak", "Nemec", "Blazek",

    # Middle Eastern
    "Al-Hassan", "Al-Ahmad", "Al-Mahmoud", "Khalil", "Haddad", "Nassar",
    "Khoury", "Saleh", "Nasser", "Mansour", "Farouk", "Rashid", "Hamdan",
    "Qureshi", "Malik", "Khan", "Chaudhry", "Siddiqui", "Rehman", "Mirza",
    "Hashmi", "Abbasi", "Bukhari", "Ansari", "Baig", "Dar", "Sheikh"
)


# ------------------------------------------------------------------------------
# IMPORT ACTIVE DIRECTORY MODULE
# ------------------------------------------------------------------------------

try {
    Import-Module ActiveDirectory -ErrorAction Stop
} catch {
    Write-Host "[ERROR] Could not import ActiveDirectory module." -ForegroundColor Red
    Write-Host "        Ensure this script is run on a Domain Controller." -ForegroundColor Red
    exit 1
}


# ------------------------------------------------------------------------------
# PRINT HEADER BANNER
# ------------------------------------------------------------------------------

Write-Host ""
Write-Host "==============================" -ForegroundColor Cyan
Write-Host " ACTIVE DIRECTORY USER GENERATOR" -ForegroundColor Cyan
Write-Host " Author: Jenna Frank" -ForegroundColor Cyan
Write-Host " Target: $TARGET_COUNT users in _USERS OU" -ForegroundColor Cyan
Write-Host "==============================" -ForegroundColor Cyan
Write-Host ""


# ------------------------------------------------------------------------------
# CREATE _USERS ORGANIZATIONAL UNIT (if it doesn't already exist)
# ------------------------------------------------------------------------------

$ouPath = "OU=$OU_NAME,DC=" + $DOMAIN.Replace(".", ",DC=")

try {
    Get-ADOrganizationalUnit -Identity $ouPath -ErrorAction Stop | Out-Null
    Write-Host "[*] OU '$OU_NAME' already exists. Skipping creation." -ForegroundColor Yellow
} catch [Microsoft.ActiveDirectory.Management.ADIdentityNotFoundException] {
    try {
        New-ADOrganizationalUnit `
            -Name $OU_NAME `
            -ProtectedFromAccidentalDeletion $false `
            -ErrorAction Stop
        Write-Host "[+] OU '$OU_NAME' created successfully." -ForegroundColor Green
    } catch {
        Write-Host "[ERROR] Could not create OU: $($_.Exception.Message)" -ForegroundColor Red
        exit 1
    }
}

Write-Host ""


# ------------------------------------------------------------------------------
# CONVERT THE DEFAULT PASSWORD TO A SECURESTRING
# All New-ADUser calls require SecureString for -AccountPassword
# ------------------------------------------------------------------------------

$securePassword = ConvertTo-SecureString $PASSWORD_FOR_USERS -AsPlainText -Force


# ------------------------------------------------------------------------------
# TRACK RESULTS
# ------------------------------------------------------------------------------

$createdCount  = 0
$skippedCount  = 0


# ------------------------------------------------------------------------------
# MAIN LOOP — generate and create users
# ------------------------------------------------------------------------------

for ($i = 0; $i -lt $TARGET_COUNT; $i++) {

    # Randomly select a first and last name from the arrays
    $firstName   = $firstNames  | Get-Random
    $lastName    = $lastNames   | Get-Random

    # Build username: first initial + full last name, all lowercase
    # e.g., Jenna Frank -> jfrank
    $username    = ($firstName[0] + $lastName).ToLower()

    # Remove any spaces or special characters from username
    # (catches names like Al-Hassan -> becomes aalhassan)
    $username    = $username -replace '[^a-z0-9]', ''

    # Build display name: "First Last"
    $displayName = "$firstName $lastName"

    # Build User Principal Name: username@domain
    $upn         = "$username@$DOMAIN"

    # Print progress counter
    Write-Host "Creating user " -NoNewline
    Write-Host "$($i + 1)/$TARGET_COUNT" -ForegroundColor White -NoNewline
    Write-Host " — " -NoNewline
    Write-Host $username -ForegroundColor Cyan

    # Attempt to create the user account
    try {
        New-ADUser `
            -AccountPassword      $securePassword `
            -GivenName            $firstName `
            -Surname              $lastName `
            -DisplayName          $displayName `
            -Name                 $username `
            -SamAccountName       $username `
            -UserPrincipalName    $upn `
            -Path                 $TARGET_OU `
            -Description          "Generated lab user" `
            -PasswordNeverExpires $true `
            -Enabled              $true `
            -ErrorAction          Stop

        $createdCount++

    } catch [Microsoft.ActiveDirectory.Management.ADIdentityAlreadyExistsException] {
        # Username already exists — this is expected when random combinations repeat
        Write-Host "  [SKIP] $username already exists" -ForegroundColor Yellow
        $skippedCount++

    } catch {
        # Any other error — log and continue, don't crash the run
        Write-Host "  [ERROR] $username — $($_.Exception.Message)" -ForegroundColor Red
        $skippedCount++
    }
}


# ------------------------------------------------------------------------------
# SUMMARY
# ------------------------------------------------------------------------------

Write-Host ""
Write-Host "=============================" -ForegroundColor Green
Write-Host " COMPLETE" -ForegroundColor Green
Write-Host "=============================" -ForegroundColor Green
Write-Host (" Users created:         " + $createdCount)  -ForegroundColor Green
Write-Host (" Duplicates/errors:     " + $skippedCount)  -ForegroundColor Yellow
Write-Host (" Total attempts:        " + ($createdCount + $skippedCount))
Write-Host "=============================" -ForegroundColor Green
Write-Host ""
Write-Host "Verify results with:" -ForegroundColor Gray
Write-Host "  Get-ADUser -Filter * -SearchBase `"$TARGET_OU`" | Measure-Object" -ForegroundColor Gray
Write-Host ""

# Local fresh demo DB only. Never merge this branch or run against production.
$ErrorActionPreference = 'Stop'
$connection = New-Object System.Data.SqlClient.SqlConnection
$connection.ConnectionString = 'Data Source=.\SQLEXPRESS;Initial Catalog=NirmaanXDB;Integrated Security=True;Encrypt=True;TrustServerCertificate=True;'
$connection.Open()
try {
    $check = $connection.CreateCommand()
    $check.CommandText = 'SELECT COUNT(*) FROM dbo.Users;'
    if ([int]$check.ExecuteScalar() -ne 0) {
        throw 'This script is restricted to a fresh test database with zero users.'
    }
    $check.Dispose()

    $password = Read-Host 'Choose a temporary test password (not your real password)' -AsSecureString
    if ($password.Length -lt 8) { throw 'Choose at least 8 characters and run again.' }
    $salt = New-Object byte[] 16
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    try { $rng.GetBytes($salt) } finally { $rng.Dispose() }
    $ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($password)
    try {
        $plain = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr)
        $algorithm = [System.Security.Cryptography.HashAlgorithmName]::SHA256
        $k = [System.Security.Cryptography.Rfc2898DeriveBytes]::new($plain, $salt, 600000, $algorithm)
        try {
            $hash = 'PBKDF2-SHA256$600000$' + [Convert]::ToBase64String($salt) + '$' + [Convert]::ToBase64String($k.GetBytes(32))
        } finally { $k.Dispose() }
    } finally {
        [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr)
        Remove-Variable plain -ErrorAction SilentlyContinue
    }

    $cmd = $connection.CreateCommand()
    $cmd.CommandText = @'
SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF EXISTS(SELECT 1 FROM dbo.Users WITH (UPDLOCK,HOLDLOCK))
    THROW 50001,'This is not a fresh test database.',1;
IF EXISTS(SELECT 1 FROM dbo.Schools WHERE UDISECode='99999999999')
    THROW 50002,'Test school already exists.',1;
INSERT dbo.Users(FullName,Email,PasswordHash,IsActive)
VALUES(N'Test Representative',N'requirements.test@example.invalid',@Hash,1);
DECLARE @UserID INT=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.UserRoles(UserID,RoleID)
SELECT @UserID,RoleID FROM dbo.Roles WHERE RoleName=N'School Representative' AND IsActive=1;
IF @@ROWCOUNT <> 1 THROW 50003,'School Representative role missing.',1;
INSERT dbo.Schools(UDISECode,SchoolName,SchoolType,Address,Taluka,District,State,VerificationStatus)
VALUES('99999999999',N'Test School',N'Government Test',N'Dummy Address',N'Karad',N'Satara',N'Maharashtra',N'Approved');
DECLARE @SchoolID INT=CONVERT(INT,SCOPE_IDENTITY());
INSERT dbo.SchoolMembers(SchoolID,UserID,Designation,IsPrimary,IsActive)
VALUES(@SchoolID,@UserID,N'Test Representative',1,1);
COMMIT TRANSACTION;
'@
    $cmd.Parameters.Add('@Hash',[System.Data.SqlDbType]::NVarChar,255).Value = $hash
    [void]$cmd.ExecuteNonQuery()
    $cmd.Dispose()
    Write-Host 'TEST ACCOUNT CREATED SUCCESSFULLY'
    Write-Host 'Email: requirements.test@example.invalid'
    Write-Host 'Password: the temporary password you chose.'
} finally {
    $connection.Dispose()
    Remove-Variable hash,password,plain -ErrorAction SilentlyContinue
}

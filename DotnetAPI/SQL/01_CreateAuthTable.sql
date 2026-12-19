USE DotNetCourseDatabase
GO

-- pinakas gia login: email + hash kai salt tou kwdikou (ftiaxnetai mono an den yparxei)
IF OBJECT_ID('TutorialAppSchema.Auth') IS NULL
CREATE TABLE TutorialAppSchema.Auth (
    Email NVARCHAR(50),
    PasswordHash VARBINARY(MAX),
    PasswordSalt VARBINARY(MAX)
)
GO



SELECT [Email],
       [PasswordHash],
       [PasswordSalt]
FROM TutorialAppSchema.Auth where Email =''

SELECT [UserId],
       [FirstName],
       [LastName],
       [Email],
       [Gender],
       [Active]
FROM TutorialAppSchema.Users WHERE FirstName = 'Test'

SELECT UserId FROM TutorialAppSchema.Users WHERE Email = ''
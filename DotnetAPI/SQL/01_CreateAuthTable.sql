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

CREATE TABLE TutorialAppSchema.Posts(
    PostId INT IDENTITY(1,1),
    UserId INT,
    PostTitle NVARCHAR(255),
    PostContent NVARCHAR(MAX),
    PostCreated DATETIME,
    PostUpdated DATETIME
)

CREATE CLUSTERED INDEX cix_Posts_UserId_PostId ON TutorialAppSchema.Posts(UserId, PostId)

SELECT [PostId],
       [UserId],
       [PostTitle],
       [PostContent],
       [PostCreated],
       [PostUpdated]
FROM TutorialAppSchema.Posts

INSERT INTO TutorialAppSchema.Posts([PostId],
       [UserId],
       [PostTitle],
       [PostContent],
       [PostCreated],
       [PostUpdated]) VALUES ()
       
SELECT GETDATE()

UPDATE TutorialAppSchema.Posts 
    SET UserId = 1002
    WHERE PostId = 1
       

SELECT * FROM TutorialAppSchema.Posts
    WHERE PostTitle LIKE '%search%'
        OR PostContent LIKE '%search%'
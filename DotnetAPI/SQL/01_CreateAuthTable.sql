USE DotNetCourseDatabase;


GO
-- pinakas gia login: email + hash kai salt tou kwdikou (ftiaxnetai mono an den yparxei)
IF OBJECT_ID('TutorialAppSchema.Auth') IS NULL
    CREATE TABLE TutorialAppSchema.Auth (
        Email        NVARCHAR (50)  ,
        PasswordHash VARBINARY (MAX),
        PasswordSalt VARBINARY (MAX)
    );


GO
SELECT [Email],
       [PasswordHash],
       [PasswordSalt]
FROM   TutorialAppSchema.Auth
WHERE  Email = '';

SELECT [UserId],
       [FirstName],
       [LastName],
       [Email],
       [Gender],
       [Active]
FROM   TutorialAppSchema.Users
WHERE  FirstName = 'Test';

SELECT UserId
FROM   TutorialAppSchema.Users
WHERE  Email = '';

/*
CREATE TABLE TutorialAppSchema.Posts(
    PostId INT IDENTITY(1,1),
    UserId INT,
    PostTitle NVARCHAR(255),
    PostContent NVARCHAR(MAX),
    PostCreated DATETIME,
    PostUpdated DATETIME
)

CREATE CLUSTERED INDEX cix_Posts_UserId_PostId ON TutorialAppSchema.Posts(UserId, PostId)
*/
SELECT [PostId],
       [UserId],
       [PostTitle],
       [PostContent],
       [PostCreated],
       [PostUpdated]
FROM   TutorialAppSchema.Posts;

/*
INSERT INTO TutorialAppSchema.Posts([PostId],
       [UserId],
       [PostTitle],
       [PostContent],
       [PostCreated],
       [PostUpdated]) VALUES ()
*/
SELECT GETDATE();

UPDATE TutorialAppSchema.Posts
SET    UserId = 1002
WHERE  PostId = 1;

SELECT *
FROM   TutorialAppSchema.Posts
WHERE  PostTitle LIKE '%search%'
       OR PostContent LIKE '%search%';


GO
ALTER PROCEDURE TutorialAppSchema.spUsers_Get
/*EXEC TutorialAppSchema.spUsers_Get @UserId=3 */
    @UserId INT=NULL
    , @Active BIT = NULL 
AS
BEGIN
    -- IF OBJECT_ID('tempdb..#AverageDeptSalary', 'U') IS NOT NULL
    -- BEGIN
    --     DROP TABLE #AverageDeptSalary
    -- END

    DROP TABLE IF EXISTS #AverageDeptSalary

    SELECT UserJobInfo.Department
        , AVG(UserSalary.Salary) AvgSalary
        INTO #AverageDeptSalary
    FROM   TutorialAppSchema.Users AS Users
        LEFT JOIN
           TutorialAppSchema.UserSalary AS UserSalary
           ON UserSalary.UserId = Users.UserId
        LEFT JOIN
           TutorialAppSchema.UserJobInfo AS UserJobInfo
           ON UserJobInfo.UserId = Users.UserId
        GROUP BY UserJobInfo.Department

    CREATE CLUSTERED INDEX cix_AverageDeptSalary_Department ON #AverageDeptSalary(Department)

    SELECT [Users].[UserId],
           [Users].[FirstName],
           [Users].[LastName],
           [Users].[Email],
           [Users].[Gender],
           [Users].[Active],
           UserSalary.Salary,
           UserJobInfo.Department,
           UserJobInfo.JobTitle,
           AvgSalary.AvgSalary
    FROM   TutorialAppSchema.Users AS Users
        LEFT OUTER JOIN
            TutorialAppSchema.UserSalary AS UserSalary
            ON UserSalary.UserId = Users.UserId
        LEFT OUTER JOIN
            TutorialAppSchema.UserJobInfo AS UserJobInfo
            ON UserJobInfo.UserId = Users.UserId
        LEFT JOIN #AverageDeptSalary AS AvgSalary
            ON AvgSalary.Department = UserJobInfo.Department
        --    OUTER APPLY (SELECT   AVG(UserSalary2.Salary) AS AvgSalary
        --                 FROM     TutorialAppSchema.Users AS Users
        --                          LEFT OUTER JOIN
        --                          TutorialAppSchema.UserSalary AS UserSalary2
        --                          ON UserSalary2.UserId = Users.UserId
        --                          LEFT OUTER JOIN
        --                          TutorialAppSchema.UserJobInfo AS UserJobInfo2
        --                          ON UserJobInfo2.UserId = Users.UserId
        --                 WHERE    UserJobInfo2.Department = UserJobInfo.Department
        --                 GROUP BY UserJobInfo2.Department) AS AvgSalary
    WHERE  Users.UserId = ISNULL(@UserId, Users.UserId)
        AND  ISNULL(Users.Active, 0) = COALESCE(@Active, Users.Active, 0)
END


-- UPDATE TutorialAppSchema.Posts
-- SET    UserId = 1002
-- WHERE  PostId = 1;
USE DotNetCourseDatabase;


GO
-- epistrefei to UserId me vash to Email h to UserId
CREATE OR ALTER PROCEDURE TutorialAppSchema.spUserId_Get
@Email NVARCHAR (50)=NULL, @UserId INT=NULL
AS
BEGIN
    SELECT [Users].[UserId]
    FROM   TutorialAppSchema.Users AS Users
    WHERE  Users.Email = ISNULL(@Email, Users.Email)
           AND Users.UserId = ISNULL(@UserId, Users.UserId);
END
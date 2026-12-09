-- Epilegw ti vasi pou tha xrisimopoioun ta queries
USE DotNetCourseDatabase;
GO

-- Energoi xristes me misthos, mazi me to JobInfo tous (NULL an den exoun)
SELECT [Users].[UserId],
      [Users].[FirstName] + ' ' + [Users].[LastName] AS FullName,
      [UserJobInfo].[JobTitle],
      [UserJobInfo].[Department],
      [UserSalary].[UserId],
      [UserSalary].[Salary],
      [Users].[Email],
      [Users].[Gender],
      [Users].[Active]

      FROM TutorialAppSchema.Users AS Users
            INNER JOIN TutorialAppSchema.UserSalary AS UserSalary
                ON UserSalary.UserId = Users.UserId
            LEFT JOIN TutorialAppSchema.UserJobInfo AS UserJobInfo
                ON UserJobInfo.UserId = Users.UserId
      WHERE Users.Active = 1
      ORDER BY Users.UserId DESC


-- Diagrafi misthwn me UserId apo 250 ews 750 (se sxolio gia na min ksanatreksei)
--DELETE FROM TutorialAppSchema.UserSalary WHERE UserId BETWEEN 250 AND 750 -- 501 ROWS
-- when we use between we also include the lower and upper bound of the value we are checking


--Θέλουμε να εμφανίσουμε τους μισθούς μόνο των χρηστών που υπάρχουν και στον πίνακα UserJobInfo
SELECT [UserSalary].[UserId],
      [UserSalary].[Salary]
FROM TutorialAppSchema.UserSalary
      WHERE EXISTS (
            SELECT * FROM TutorialAppSchema.UserJobInfo AS UserJobInfo  --Υπάρχει στον πίνακα UserJobInfo έστω μία εγγραφή με το ίδιο UserId που εξετάζω αυτή τη στιγμή στον πίνακα UserSalary?
                  WHERE UserJobInfo.UserId = UserSalary.UserId)
            AND  UserId <> 7 -- not equal

-- Enwnei tis grammes 2 SELECT se enan pinaka (UNION ALL: krataei kai tis diples)
SELECT [UserId],
[Salary] FROM TutorialAppSchema.UserSalary
-- UNION -- DISTINCT BETWEEN THE TWO QUERIES, Το UNION ενώνει τα αποτελέσματα δύο SELECT σε έναν ενιαίο πίνακα και αφαιρεί τις διπλότυπες γραμμές

UNION ALL -- WE DONT CARE IF IT IS DISTINCT OR NOT, WE GET ALL OF THE RECORDS FROM BOTH OF THESE QUERIES

SELECT [UserId],
[Salary] FROM TutorialAppSchema.UserSalary

-- To idio query me to prwto, gia na doume ti diafora meta ta indexes
SELECT [Users].[UserId],
[Users].[FirstName] + ' ' + [Users].[LastName] AS FullName,
[UserJobInfo].[JobTitle],
[UserJobInfo].[Department],
[UserSalary].[UserId],
[UserSalary].[Salary],
[Users].[Email],
[Users].[Gender],
[Users].[Active]

FROM TutorialAppSchema.Users AS Users
      INNER JOIN TutorialAppSchema.UserSalary AS UserSalary
            ON UserSalary.UserId = Users.UserId
      LEFT JOIN TutorialAppSchema.UserJobInfo AS UserJobInfo
            ON UserJobInfo.UserId = Users.UserId

WHERE Users.Active = 1
ORDER BY Users.UserId DESC
-- how to join more quickly add another index to out user salary tbale

-- Clustered index: taksinomei ton idio ton pinaka UserSalary me vasi to UserId
CREATE CLUSTERED INDEX cix_UserSalary_UserId ON TutorialAppSchema.UserSalary(UserId)
-- its gonna take all the records that are inside of this table and its gonna physically order them by that field


-- Nonclustered index sto JobTitle, me to Department apothikeumeno mesa sto index
CREATE NONCLUSTERED INDEX ix_UserJobInfo_JobTitle ON TutorialAppSchema.UserJobInfo(JobTitle)
      INCLUDE (Department)

-- filter index: index mono gia tous energous xristes (Active = 1)
CREATE NONCLUSTERED INDEX fix_Users_Active ON TutorialAppSchema.Users(Active)
      INCLUDE ([Email], [FirstName] , [LastName])
            WHERE Active = 1

-- built in aggregate functions ex: SUM

-- what i want to know is hoe much are we paying out for instance to each  invidual Department?
-- we could do: take the sum of the salary and lets realias this as y can see above

-- Synolo, min, max, mesos oros misthou kai arithmos atomwn gia kathe Department
SELECT ISNULL([UserJobInfo].[Department], 'No Department Listed') AS Department,
      SUM([UserSalary].[Salary]) AS Salary,
      MIN([UserSalary].[Salary]) AS MinSalary,
      MAX([UserSalary].[Salary]) AS MaxSalary,
      AVG([UserSalary].[Salary]) AS AvgSalary,
      COUNT(*) AS PeopleInDepartment,
      STRING_AGG(Users.UserId, ', ') AS UsersIds
      FROM TutorialAppSchema.Users AS Users
            INNER JOIN TutorialAppSchema.UserSalary AS UserSalary
                ON UserSalary.UserId = Users.UserId
            LEFT JOIN TutorialAppSchema.UserJobInfo AS UserJobInfo
                ON UserJobInfo.UserId = Users.UserId
      WHERE Users.Active = 1
      GROUP BY  [UserJobInfo].[Department]
      ORDER BY ISNULL([UserJobInfo].[Department], 'No Department Listed')  DESC


-- Kathe xristis mazi me ton meso oro misthou tou tmimatos tou (ypologismos me APPLY)
SELECT [Users].[UserId],
      [Users].[FirstName] + ' ' + [Users].[LastName] AS FullName,
      [UserJobInfo].[JobTitle],
      [UserJobInfo].[Department],
      DepartmentAverage.AvgSalary,
      [UserSalary].[UserId],
      [UserSalary].[Salary],
      [Users].[Email],
      [Users].[Gender],
      [Users].[Active]

      FROM TutorialAppSchema.Users AS Users
            INNER JOIN TutorialAppSchema.UserSalary AS UserSalary
                ON UserSalary.UserId = Users.UserId
            LEFT JOIN TutorialAppSchema.UserJobInfo AS UserJobInfo
                ON UserJobInfo.UserId = Users.UserId
           -- OUTER APPLY ( -- SIMILAR to LEFT JOIN
           CROSS APPLY ( -- SIMILAR to INNER JOIN
                  -- SELECT TOP 1
                  SELECT ISNULL([UserJobInfo2].[Department], 'No Department Listed') AS Department,
                        AVG([UserSalary2].[Salary]) AS AvgSalary
                        FROM TutorialAppSchema.UserSalary AS UserSalary2
                              LEFT JOIN TutorialAppSchema.UserJobInfo AS UserJobInfo2
                                ON UserJobInfo2.UserId = UserSalary2.UserId
                        WHERE [UserJobInfo2].[Department] = [UserJobInfo].[Department]
                        GROUP BY  [UserJobInfo2].[Department]
            )   AS DepartmentAverage
      WHERE Users.Active = 1
      ORDER BY Users.UserId DESC

      -- Trexousa imerominia kai wra
      SELECT GETDATE()

      -- Imerominia prin apo 5 xronia
      SELECT DATEADD(YEAR, -5, GETDATE()) -- ADD SOME AMOUNT OF TIME

      -- Diafora se xronia anamesa se 2 imerominies (edw -5)
      SELECT DATEDIFF(YEAR, GETDATE(), DATEADD(YEAR, -5, GETDATE()))

      -- Diafora se lepta: to proshmo eksartatai apo ti seira twn 2 imerominiwn
      SELECT DATEDIFF(MINUTE, DATEADD(YEAR, -5, GETDATE()), GETDATE()) --returns positive
      SELECT DATEDIFF(MINUTE, GETDATE(), DATEADD(YEAR, -5, GETDATE())) -- returns negative


      -- Prosthetei nea stili AvgSalary ston pinaka UserSalary
      ALTER TABLE TutorialAppSchema.UserSalary ADD AvgSalary DECIMAL(18,4)
      -- Elegxos: vlepw ton pinaka me ti nea stili
      SELECT * FROM TutorialAppSchema.UserSalary

      -- Gemizei to AvgSalary kathe grammis me ton meso oro misthou tou tmimatos tou
      UPDATE UserSalary
            SET UserSalary.AvgSalary = DepartmentAverage.AvgSalary
      FROM TutorialAppSchema.UserSalary AS UserSalary
            LEFT JOIN TutorialAppSchema.UserJobInfo AS UserJobInfo
                ON UserJobInfo.UserId = UserSalary.UserId
            CROSS APPLY ( -- SIMILAR to INNER JOIN
                  -- SELECT TOP 1
                  SELECT ISNULL([UserJobInfo2].[Department], 'No Department Listed') AS Department,
                        AVG([UserSalary2].[Salary]) AS AvgSalary
                        FROM TutorialAppSchema.UserSalary AS UserSalary2
                              LEFT JOIN TutorialAppSchema.UserJobInfo AS UserJobInfo2
                                ON UserJobInfo2.UserId = UserSalary2.UserId
                        WHERE ISNULL([UserJobInfo2].[Department], 'No Department Listed') = ISNULL([UserJobInfo].[Department], 'No Department Listed')
                        GROUP BY  [UserJobInfo2].[Department]
            )   AS DepartmentAverage

      -- Elegxos oti gemise to AvgSalary
      SELECT * FROM TutorialAppSchema.UserSalary

      -- Idio apotelesma me to APPLY query, alla to AvgSalary diavazetai etoimo apo ton pinaka
      SELECT [Users].[UserId],
      [Users].[FirstName] + ' ' + [Users].[LastName] AS FullName,
      [UserJobInfo].[JobTitle],
      [UserJobInfo].[Department],
      UserSalary.AvgSalary,
      [UserSalary].[UserId],
      [UserSalary].[Salary],
      [Users].[Email],
      [Users].[Gender],
      [Users].[Active]

      FROM TutorialAppSchema.Users AS Users
            INNER JOIN TutorialAppSchema.UserSalary AS UserSalary
                ON UserSalary.UserId = Users.UserId
            LEFT JOIN TutorialAppSchema.UserJobInfo AS UserJobInfo
                ON UserJobInfo.UserId = Users.UserId
      WHERE Users.Active = 1
      ORDER BY Users.UserId DESC

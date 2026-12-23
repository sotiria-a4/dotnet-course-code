# spUsers_Get: πώς το χτίζουμε βήμα βήμα

## Ο σκοπός

Θέλουμε ένα **stored procedure** που:
1. Φέρνει τους χρήστες με τον μισθό τους, το τμήμα τους και τη θέση τους.
2. Δείχνει δίπλα σε καθέναν **τον μέσο μισθό του τμήματός του**.
3. Αν του δώσεις `@UserId`, φέρνει μόνο αυτόν τον χρήστη. Αν όχι, φέρνει όλους.

**Γιατί stored procedure:** το API (ο controller) το καλεί με `EXEC`, αντί να έχει το SQL γραμμένο μέσα στον C# κώδικα. Το SQL μένει σε ένα σημείο, στη βάση, και ένα procedure κάνει δύο δουλειές (get all + get one).

---

## Βήμα 1: Ο σκελετός του procedure

```sql
GO
CREATE OR ALTER PROCEDURE TutorialAppSchema.spUsers_Get
    @UserId INT = NULL
AS
BEGIN

END
GO
```

- **`GO`**: τελειώνει το προηγούμενο batch. Χρειάζεται γιατί το `CREATE PROCEDURE` πρέπει να είναι μόνο του στο batch.
- **`CREATE OR ALTER PROCEDURE`**: φτιάξε το procedure ή, αν υπάρχει ήδη, ενημέρωσέ το.
- **`TutorialAppSchema.spUsers_Get`**: το schema, μετά το όνομα. Το `sp` στην αρχή σημαίνει stored procedure.
- **`@UserId INT = NULL`**: η παράμετρος. Το `@` σημαίνει μεταβλητή, το `INT` είναι ο τύπος της και το `= NULL` είναι η προεπιλογή, άρα η παράμετρος είναι **προαιρετική**.
- **`AS`**: εδώ τελειώνουν οι παράμετροι και αρχίζει ο κώδικας. **Οι παράμετροι μπαίνουν πάντα ΠΡΙΝ το `AS`.**
- **`BEGIN ... END`**: το σώμα του procedure.

---

## Βήμα 2: Οι χρήστες

```sql
    SELECT Users.UserId,
           Users.FirstName,
           Users.LastName,
           Users.Email,
           Users.Gender,
           Users.Active
    FROM   TutorialAppSchema.Users AS Users
```

- **`AS Users`**: σύντομο ψευδώνυμο (alias) για τον πίνακα.
- Κάθε στήλη την γράφουμε ως `Πίνακας.Στήλη`. Όταν μπουν κι άλλοι πίνακες, έτσι ξέρουμε από πού έρχεται η καθεμία.

Αποτέλεσμα: μία γραμμή ανά χρήστη.

---

## Βήμα 3: Μισθός και τμήμα με `LEFT JOIN`

```sql
    SELECT Users.UserId,
           Users.FirstName,
           Users.LastName,
           Users.Email,
           Users.Gender,
           Users.Active,
           UserSalary.Salary,              -- νέο
           UserJobInfo.Department,         -- νέο
           UserJobInfo.JobTitle            -- νέο
    FROM   TutorialAppSchema.Users AS Users
        LEFT JOIN TutorialAppSchema.UserSalary AS UserSalary
            ON UserSalary.UserId = Users.UserId
        LEFT JOIN TutorialAppSchema.UserJobInfo AS UserJobInfo
            ON UserJobInfo.UserId = Users.UserId
```

- **`LEFT JOIN`**: φέρε και τον πίνακα των μισθών. Το `LEFT` κρατάει **όλους** τους χρήστες, ακόμα κι αυτούς χωρίς μισθό (σε αυτούς ο μισθός βγαίνει `NULL`).
- **Αριστερός** είναι ο πίνακας πριν το `JOIN` (`Users`) και **δεξιός** αυτός μετά.
- **`ON ... = ...`**: έτσι ταιριάζει κάθε μισθός με τον χρήστη του, μέσω του `UserId`.

Αποτέλεσμα: κάθε χρήστης μαζί με μισθό, τμήμα και θέση.

---

## Βήμα 4: Ο μέσος μισθός ανά τμήμα (ξεχωριστά)

Πριν τον κολλήσουμε δίπλα στους χρήστες, γράφουμε τον υπολογισμό μόνο του, για να δούμε ότι δουλεύει:

```sql
    SELECT UserJobInfo2.Department,
           AVG(UserSalary2.Salary) AS AvgSalary
    FROM   TutorialAppSchema.Users AS Users2
        LEFT JOIN TutorialAppSchema.UserSalary AS UserSalary2
            ON UserSalary2.UserId = Users2.UserId
        LEFT JOIN TutorialAppSchema.UserJobInfo AS UserJobInfo2
            ON UserJobInfo2.UserId = Users2.UserId
    GROUP BY UserJobInfo2.Department
```

- **Ψευδώνυμα με `2`**: οι ίδιοι πίνακες με άλλο όνομα. Τα δίνουμε από τώρα γιατί στο επόμενο βήμα αυτό το query θα μπει **μέσα** στο κύριο, και πρέπει να ξεχωρίζουν.
- **`GROUP BY Department`**: κάνει μία ομάδα για κάθε τμήμα.
- **`AVG(...) AS AvgSalary`**: ο μέσος όρος των μισθών της κάθε ομάδας.

Με τα δεδομένα Maria IT 2000, Nikos IT 3000, Eleni HR 1500:

| Department | AvgSalary |
|---|---|
| IT | 2500 |
| HR | 1500 |

Το query αυτό βγάζει **μία γραμμή ανά τμήμα** και τους χρήστες δεν τους βλέπουμε πια. Εμείς όμως θέλουμε μία γραμμή **ανά χρήστη**, γι' αυτό πάμε στο βήμα 5.

---

## Βήμα 5: Ενώνουμε με `OUTER APPLY`

Βάζουμε το query του βήματος 4 μέσα στο query του βήματος 3:

```sql
    SELECT Users.UserId,
           Users.FirstName,
           Users.LastName,
           Users.Email,
           Users.Gender,
           Users.Active,
           UserSalary.Salary,
           UserJobInfo.Department,
           UserJobInfo.JobTitle,
           AvgSalary.AvgSalary                         -- νέο
    FROM   TutorialAppSchema.Users AS Users
        LEFT JOIN TutorialAppSchema.UserSalary AS UserSalary
            ON UserSalary.UserId = Users.UserId
        LEFT JOIN TutorialAppSchema.UserJobInfo AS UserJobInfo
            ON UserJobInfo.UserId = Users.UserId
        OUTER APPLY (                                  -- νέο
            SELECT AVG(UserSalary2.Salary) AS AvgSalary
            FROM   TutorialAppSchema.Users AS Users2
                LEFT JOIN TutorialAppSchema.UserSalary AS UserSalary2
                    ON UserSalary2.UserId = Users2.UserId
                LEFT JOIN TutorialAppSchema.UserJobInfo AS UserJobInfo2
                    ON UserJobInfo2.UserId = Users2.UserId
            WHERE  UserJobInfo2.Department = UserJobInfo.Department
        ) AS AvgSalary
```

- **`OUTER APPLY ( ... )`**: για **κάθε γραμμή** του κύριου query, δηλαδή για κάθε χρήστη, τρέξε το μικρό query από την αρχή και κόλλησε το αποτέλεσμα δίπλα.
- **`WHERE UserJobInfo2.Department = UserJobInfo.Department`**: η πιο σημαντική γραμμή. Αριστερά είναι το τμήμα των γραμμών του μικρού query (με `2`, όλοι οι χρήστες) και δεξιά **το τμήμα του χρήστη της τρέχουσας γραμμής** (χωρίς `2`, απ' έξω). Λέει: "από όλους, κράτα όσους είναι στο τμήμα αυτού του χρήστη".
- **`) AS AvgSalary`**: το όνομα του αποτελέσματος του μικρού query. Είναι προσωρινό και δεν αποθηκεύεται στη βάση.
- **`AvgSalary.AvgSalary`** στο `SELECT`: από το `AvgSalary` (το APPLY), πάρε τη στήλη `AvgSalary`.
- **`OUTER`**: αν το μικρό query δεν βρει τίποτα, ο χρήστης μένει στο αποτέλεσμα με `NULL` (σαν το `LEFT JOIN`).
- Το `Department` και το `GROUP BY` δεν χρειάζονται πια μέσα στο APPLY, γιατί το τμήμα το έχουμε ήδη απ' έξω.

### Η ουσία: τρέχει για κάθε γραμμή, άρα για κάθε χρήστη, με το δικό του department

| Γραμμή (χρήστης) | Department | Το WHERE γίνεται | Μένουν | AVG |
|---|---|---|---|---|
| Maria | IT | `= 'IT'` | Maria, Nikos | 2500 |
| Nikos | IT | `= 'IT'` | Maria, Nikos | 2500 |
| Eleni | HR | `= 'HR'` | Eleni | 1500 |

Κάθε νέα γραμμή είναι νέος χρήστης, άρα νέο department στο `WHERE` και νέο AVG.

| FirstName | Department | Salary | AvgSalary |
|---|---|---|---|
| Maria | IT | 2000 | 2500 |
| Nikos | IT | 3000 | 2500 |
| Eleni | HR | 1500 | 1500 |

**Διαφορά από το βήμα 4:**
- `GROUP BY` μόνο του: μία γραμμή ανά **department** (οι χρήστες χάνονται).
- `OUTER APPLY`: μία γραμμή ανά **χρήστη**, με δίπλα το AVG του **δικού του** department.
---

## Βήμα 6: Το φίλτρο για τον έναν χρήστη

Στο τέλος του query, πριν το `END`:

```sql
    WHERE Users.UserId = ISNULL(@UserId, Users.UserId)
```

- **`ISNULL(@UserId, Users.UserId)`**: αν το `@UserId` δεν είναι `NULL`, χρησιμοποίησε αυτό. Αν είναι `NULL`, χρησιμοποίησε το `Users.UserId`.
- Αν **δώσεις** `@UserId = 3`, η συνθήκη γίνεται `WHERE Users.UserId = 3`: μόνο ο χρήστης 3.
- Αν **δεν δώσεις** τίποτα, γίνεται `WHERE Users.UserId = Users.UserId`, που ισχύει πάντα: όλοι.

Ένα procedure για δύο endpoints: "get all users" και "get single user".

---
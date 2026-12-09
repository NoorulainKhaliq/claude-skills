# Hunt list

Failure modes every reviewer checks a diff against. At most 15 items: when a lesson in `LESSONS.md` keeps coming back, promote it here and drop the least useful item.

1. **Empty and missing input:** nil, empty string, empty list, a record that was deleted.
2. **Errors from outside:** a timeout, a 500, or a malformed response from an API, a queue or the database, and what the user sees then.
3. **Running twice:** a retry, a double click, a job that runs again. Is the result the same (idempotent)?
4. **Two at once:** two requests changing the same row. Is there a lock, a unique index, or a check-then-write race?
5. **Authorization:** can a user read or change something that isn't theirs by changing an id?
6. **Input trust:** user input reaching SQL, shell, HTML or a file path without escaping or validation.
7. **Data changes:** a migration or backfill that locks a big table, can't be rolled back, or breaks code still running the old version.
8. **Money and counts:** rounding, units (cents vs dollars, cases vs units), off-by-one, time zones and dates at midnight.
9. **Partial failure:** step 2 of 3 fails. Is anything left half-written? Is it in a transaction?
10. **Callers:** a changed signature, return value or schema. Every caller and consumer updated?
11. **Tests that can't fail:** tests that mock the thing under test, assert only "no error", or were changed to match the code.
12. **Secrets and logs:** keys in code, or personal data written to logs.

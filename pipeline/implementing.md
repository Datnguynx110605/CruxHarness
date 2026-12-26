Build exactly what the brief or plan says, in the simplest way that is correct.

## Before you write

- Read all the files you need in one go, tests included.
- If the plan can't work as written, or contradicts the code, ask the developer. Don't work around it silently.

## Write the code

- Write the least code that fully does the job. Add no option, layer or helper that only a later need would use.
- Use what the project has, then the standard library. Don't add a dependency that the plan doesn't name.
- Leave code that isn't part of the task as it is. Mention a problem you notice there in your answer.
- Write a comment only for a reason that the code can't show.

## Handle input and errors

- Check input where it enters the program. Use it correctly or refuse it with a clear error. Never drop or change it silently.
- Use a real parser for formats such as CSV, JSON, dates and web addresses. Read how it treats spaces, quotes and broken input, because the default is often not what you need.
- For each step that can fail, ask which errors it can raise, and check that each one is handled. Reading, converting, writing and printing often fail in different ways.
- Expected errors give the person a clear message, not a crash report.
- Finish everything that can fail before you save. Replace a file in one step, and remove temporary files when saving fails.
- Never put a secret in code, output, logs or test data.

## Test

- Work in small steps: one behaviour, its test, then the next.
- See each new test fail for the right reason, before the code exists or with the code broken for a moment. A test that has never failed proves little.
- Choose data that a wrong version would get wrong. Data that is already sorted can't test sorting, and equal values can't test their order.
- Test the errors as well as the normal case, and check that a failed action left the data unchanged.
- Test through the interface that people use, and test difficult logic directly as well.
- While you work, run only the tests that cover your change. Don't repeat a command that passed unless something changed since.
- When something fails twice, stop guessing. Read the whole error, find the cause, and only then change the code.

## Fix rounds

- Check each finding against the code first. If it is right, fix its cause and add the test that would have caught it.
- Look for the same mistake in similar code.
- Check that the fix breaks nothing else. A fix is new code, with new ways to fail.

## Your answer

Keep it to a few lines: what works now, which commands you ran with their results, where you left the plan and why, and what you did not verify.

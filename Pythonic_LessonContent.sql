USE PythonicDB;
GO

UPDATE Topics SET Content = N'<p>A <strong>variable</strong> is a name that points to a value. Think of it as a labelled box: you put a value in, and later you use the label to get it back. In Python you create a variable simply by giving it a value with the <code>=</code> sign.</p>
<pre><code>name = "Pema"
age = 19
height = 1.62
is_student = True

print(name)
print(age)</code></pre>
<p>Python works out the type of each value by itself, so you never have to declare it.</p>
<!--more-->
<h3>The four basic data types</h3>
<ul>
<li><strong>int</strong> - whole numbers, such as <code>19</code> or <code>-4</code>.</li>
<li><strong>float</strong> - numbers with a decimal point, such as <code>1.62</code>.</li>
<li><strong>str</strong> - text, written inside quotes, such as <code>"Pema"</code>.</li>
<li><strong>bool</strong> - either <code>True</code> or <code>False</code>.</li>
</ul>
<h3>Checking a type</h3>
<p>The built-in <code>type()</code> function tells you what kind of value you have.</p>
<pre><code>print(type(19))
print(type(1.62))
print(type("Pema"))
print(type(True))</code></pre>
<h3>Converting between types</h3>
<p>Text from a form or file is always a <code>str</code>. To do maths with it, convert it first.</p>
<pre><code>age_text = "19"
next_year = int(age_text) + 1
print(next_year)</code></pre>
<div class="tip"><strong>Tip:</strong> variable names are case-sensitive (<code>Age</code> and <code>age</code> are different), can contain letters, numbers and underscores, and cannot start with a number.</div>' WHERE SortOrder = 1;
GO

UPDATE Topics SET Content = N'<p>An <strong>operator</strong> is a symbol that does something with values, and an <strong>expression</strong> is a combination of values and operators that Python works out into a single result, like <code>2 + 3</code>.</p>
<pre><code>print(7 + 3)
print(7 - 3)
print(7 * 3)
print(7 / 2)</code></pre>
<!--more-->
<h3>Arithmetic operators</h3>
<ul>
<li><code>+</code> <code>-</code> <code>*</code> add, subtract, multiply.</li>
<li><code>/</code> divides and always gives a float: <code>7 / 2</code> is <code>3.5</code>.</li>
<li><code>//</code> floor division, which drops the decimal part: <code>7 // 2</code> is <code>3</code>.</li>
<li><code>%</code> the remainder: <code>7 % 2</code> is <code>1</code>.</li>
<li><code>**</code> power: <code>2 ** 3</code> is <code>8</code>.</li>
</ul>
<h3>Comparison operators</h3>
<p>These compare two values and give back a <code>bool</code>: <code>==</code> (equal), <code>!=</code> (not equal), <code>&lt;</code>, <code>&gt;</code>, <code>&lt;=</code>, <code>&gt;=</code>.</p>
<pre><code>print(5 == 5)
print(5 != 5)
print(5 &gt; 3)</code></pre>
<div class="tip"><strong>Careful:</strong> a single <code>=</code> stores a value in a variable. Two equals signs <code>==</code> ask whether two values are equal.</div>
<h3>Logical operators</h3>
<p>Combine true/false values with <code>and</code>, <code>or</code> and <code>not</code>.</p>
<pre><code>age = 20
has_id = True
print(age &gt;= 18 and has_id)
print(not (age &gt; 30))</code></pre>
<h3>Order of operations</h3>
<p>Python follows the usual maths order: brackets first, then <code>**</code>, then <code>*</code> <code>/</code> <code>//</code> <code>%</code>, then <code>+</code> <code>-</code>.</p>
<pre><code>print(2 + 3 * 4)
print((2 + 3) * 4)</code></pre>' WHERE SortOrder = 2;
GO

UPDATE Topics SET Content = N'<p>Normally Python runs your code from top to bottom. <strong>Control flow</strong> lets your program make decisions and repeat actions.</p>
<h3>Making decisions with if, elif and else</h3>
<pre><code>score = 72

if score &gt;= 80:
    print("Distinction")
elif score &gt;= 50:
    print("Pass")
else:
    print("Try again")</code></pre>
<!--more-->
<p>Python decides which lines belong inside a block by their <strong>indentation</strong> (the spaces at the start of the line). Always indent the lines under an <code>if</code> by the same amount, usually four spaces. A colon <code>:</code> ends each <code>if</code>, <code>elif</code> and <code>else</code> line.</p>
<h3>Repeating with a for loop</h3>
<p>A <code>for</code> loop repeats a block a set number of times. <code>range(3)</code> gives the numbers 0, 1 and 2.</p>
<pre><code>for i in range(3):
    print("Round", i)</code></pre>
<h3>Repeating with a while loop</h3>
<p>A <code>while</code> loop keeps going as long as its condition is <code>True</code>.</p>
<pre><code>count = 0
while count &lt; 3:
    print(count)
    count = count + 1</code></pre>
<h3>break and continue</h3>
<ul>
<li><code>break</code> leaves the loop immediately.</li>
<li><code>continue</code> skips the rest of this round and jumps to the next one.</li>
</ul>
<pre><code>for n in range(10):
    if n == 3:
        continue
    if n == 6:
        break
    print(n)</code></pre>
<div class="tip"><strong>Tip:</strong> if a <code>while</code> loop never changes its condition, it runs forever. Always make sure something inside the loop can make the condition false.</div>' WHERE SortOrder = 3;
GO

UPDATE Topics SET Content = N'<p>A <strong>function</strong> is a named block of code that you can run whenever you need it. Functions stop you repeating yourself and make programs easier to read.</p>
<pre><code>def greet(name):
    return "Hello, " + name

print(greet("Pema"))
print(greet("Dorji"))</code></pre>
<!--more-->
<h3>Parts of a function</h3>
<ul>
<li><code>def</code> starts the definition.</li>
<li>The names in brackets, like <code>name</code>, are the <strong>parameters</strong>.</li>
<li>The values you pass when calling the function, like <code>"Pema"</code>, are the <strong>arguments</strong>.</li>
<li><code>return</code> sends a value back to whoever called the function, and ends the function.</li>
</ul>
<h3>Default parameter values</h3>
<p>You can give a parameter a default, which is used when the caller leaves it out.</p>
<pre><code>def add(a, b=10):
    return a + b

print(add(5))
print(add(5, 1))</code></pre>
<h3>print versus return</h3>
<p><code>print</code> only shows something on the screen. <code>return</code> hands a value back so you can use it in more code.</p>
<pre><code>def square(x):
    return x * x

result = square(4)
print(result + 1)</code></pre>
<div class="tip"><strong>Good to know:</strong> a function with no <code>return</code> statement gives back the special value <code>None</code>.</div>' WHERE SortOrder = 4;
GO

UPDATE Topics SET Content = N'<p>A <strong>list</strong> stores many values in one variable, in order. You write it with square brackets.</p>
<pre><code>fruits = ["apple", "banana", "cherry"]
print(fruits)
print(len(fruits))</code></pre>
<!--more-->
<h3>Using list items</h3>
<p>Each item has a position called an <strong>index</strong>, and counting starts at <strong>0</strong>.</p>
<pre><code>fruits = ["apple", "banana", "cherry"]
print(fruits[0])
print(fruits[2])

fruits.append("mango")
print(fruits)</code></pre>
<p>Useful list tools: <code>append()</code> adds to the end, <code>remove()</code> deletes an item, <code>len()</code> counts the items, and a <code>for</code> loop can visit each item.</p>
<pre><code>for fruit in fruits:
    print(fruit.upper())</code></pre>
<h3>Tuples</h3>
<p>A <strong>tuple</strong> looks like a list but uses round brackets, and it cannot be changed after it is created. This makes it good for fixed data like coordinates.</p>
<pre><code>point = (3, 4)
print(point[0])</code></pre>
<h3>Dictionaries</h3>
<p>A <strong>dictionary</strong> stores pairs of keys and values. You look up a value by its key instead of by a position.</p>
<pre><code>student = {"name": "Dorji", "age": 20}
print(student["name"])

student["age"] = 21
print(student)</code></pre>
<div class="tip"><strong>Remember:</strong> lists use <code>[ ]</code>, tuples use <code>( )</code> and dictionaries use <code>{ }</code>.</div>' WHERE SortOrder = 5;
GO

IF NOT EXISTS (SELECT 1 FROM Questions)
BEGIN
    DECLARE @t1 INT = (SELECT TopicId FROM Topics WHERE SortOrder = 1);
    DECLARE @t2 INT = (SELECT TopicId FROM Topics WHERE SortOrder = 2);
    DECLARE @t3 INT = (SELECT TopicId FROM Topics WHERE SortOrder = 3);
    DECLARE @t4 INT = (SELECT TopicId FROM Topics WHERE SortOrder = 4);
    DECLARE @t5 INT = (SELECT TopicId FROM Topics WHERE SortOrder = 5);
    INSERT INTO Questions (TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation, Source)
    VALUES (@t1, N'Which line correctly creates a variable that holds the text Hello?', N'msg = Hello', N'msg = "Hello"', N'"Hello" = msg', N'msg == "Hello"', 'B', 'Easy', N'Text must be inside quotes, and the variable name goes on the left of a single = sign.', 'Manual');
    INSERT INTO Questions (TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation, Source)
    VALUES (@t1, N'What data type is the value 3.14?', N'float', N'int', N'str', N'bool', 'A', 'Easy', N'Numbers with a decimal point are floats.', 'Manual');
    INSERT INTO Questions (TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation, Source)
    VALUES (@t1, N'Which data type is the value True?', N'int', N'str', N'bool', N'float', 'C', 'Easy', N'True and False are the two bool values.', 'Manual');
    INSERT INTO Questions (TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation, Source)
    VALUES (@t1, N'What is the result of int("7") + 3 ?', N'"73"', N'73', N'Error', N'10', 'D', 'Medium', N'int("7") turns the text into the number 7, and 7 + 3 is 10.', 'Manual');
    INSERT INTO Questions (TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation, Source)
    VALUES (@t1, N'Which of these is NOT a valid variable name in Python?', N'my_score', N'score2', N'2score', N'_score', 'C', 'Medium', N'A variable name cannot start with a number.', 'Manual');
    INSERT INTO Questions (TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation, Source)
    VALUES (@t2, N'What is the result of 7 // 2 ?', N'3.5', N'4', N'3', N'1', 'C', 'Easy', N'// is floor division. It divides and drops the decimal part, so 7 // 2 is 3.', 'Manual');
    INSERT INTO Questions (TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation, Source)
    VALUES (@t2, N'What is the result of 10 % 3 ?', N'1', N'0', N'3', N'3.33', 'A', 'Easy', N'% gives the remainder. 10 divided by 3 is 3 with 1 left over.', 'Manual');
    INSERT INTO Questions (TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation, Source)
    VALUES (@t2, N'Which operator checks whether two values are equal?', N'=', N'==', N'!=', N'<=', 'B', 'Easy', N'== compares two values. A single = stores a value in a variable.', 'Manual');
    INSERT INTO Questions (TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation, Source)
    VALUES (@t2, N'What is the result of 2 + 3 * 4 ?', N'20', N'24', N'9', N'14', 'D', 'Medium', N'Multiplication happens before addition, so 3 * 4 = 12, then 2 + 12 = 14.', 'Manual');
    INSERT INTO Questions (TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation, Source)
    VALUES (@t2, N'What does print(not (5 > 3)) show?', N'True', N'False', N'5', N'Error', 'B', 'Medium', N'5 > 3 is True, and not reverses it to False.', 'Manual');
    INSERT INTO Questions (TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation, Source)
    VALUES (@t3, N'Which keyword adds a second condition after an if statement?', N'else if', N'elseif', N'otherwise', N'elif', 'D', 'Easy', N'Python uses elif, short for else if.', 'Manual');
    INSERT INTO Questions (TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation, Source)
    VALUES (@t3, N'Which numbers does range(3) produce in a for loop?', N'1, 2, 3', N'0, 1, 2', N'0, 1, 2, 3', N'3', 'B', 'Easy', N'range(3) starts at 0 and stops before 3.', 'Manual');
    INSERT INTO Questions (TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation, Source)
    VALUES (@t3, N'How does Python know which lines belong inside an if block?', N'By their indentation', N'By curly braces { }', N'By semicolons', N'By round brackets ( )', 'A', 'Easy', N'Python uses indentation, the spaces at the start of the line, to group code.', 'Manual');
    INSERT INTO Questions (TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation, Source)
    VALUES (@t3, N'Which loop keeps running as long as its condition is True?', N'for', N'if', N'while', N'elif', 'C', 'Medium', N'A while loop checks its condition before every round.', 'Manual');
    INSERT INTO Questions (TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation, Source)
    VALUES (@t3, N'What does the break statement do inside a loop?', N'Skips to the next round', N'Leaves the loop immediately', N'Restarts the loop', N'Stops the whole program', 'B', 'Medium', N'break exits the loop straight away. continue is the one that skips to the next round.', 'Manual');
    INSERT INTO Questions (TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation, Source)
    VALUES (@t4, N'Which keyword is used to define a function in Python?', N'func', N'define', N'def', N'function', 'C', 'Easy', N'Functions start with def.', 'Manual');
    INSERT INTO Questions (TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation, Source)
    VALUES (@t4, N'What does the return statement do?', N'Sends a value back to the caller and ends the function', N'Prints a value on the screen', N'Starts a loop', N'Defines a new variable', 'A', 'Easy', N'return hands a value back to the code that called the function.', 'Manual');
    INSERT INTO Questions (TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation, Source)
    VALUES (@t4, N'Given def add(a, b=10): return a + b, what does add(5) give?', N'5', N'10', N'Error', N'15', 'D', 'Medium', N'b was not given, so it uses its default of 10. 5 + 10 = 15.', 'Manual');
    INSERT INTO Questions (TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation, Source)
    VALUES (@t4, N'The names listed in brackets in a function definition are called what?', N'Returns', N'Parameters', N'Modules', N'Loops', 'B', 'Medium', N'Parameters are the names in the definition. Arguments are the values passed in when you call it.', 'Manual');
    INSERT INTO Questions (TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation, Source)
    VALUES (@t4, N'What does a function give back if it has no return statement?', N'0', N'An empty string', N'None', N'An error', 'C', 'Hard', N'A function without return gives back None, Python''s way of saying no value.', 'Manual');
    INSERT INTO Questions (TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation, Source)
    VALUES (@t5, N'What is the index of the FIRST item in a Python list?', N'0', N'1', N'-1', N'first', 'A', 'Easy', N'Python counts positions from 0.', 'Manual');
    INSERT INTO Questions (TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation, Source)
    VALUES (@t5, N'Which list method adds an item to the END of the list?', N'add', N'insert_end', N'push', N'append', 'D', 'Easy', N'append() adds one item at the end.', 'Manual');
    INSERT INTO Questions (TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation, Source)
    VALUES (@t5, N'What does len(["a", "b", "c"]) return?', N'2', N'3', N'4', N'1', 'B', 'Easy', N'len() counts the items. There are three.', 'Manual');
    INSERT INTO Questions (TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation, Source)
    VALUES (@t5, N'Which of these data structures cannot be changed after it is created?', N'list', N'dictionary', N'tuple', N'none of them', 'C', 'Medium', N'Tuples are immutable, meaning they cannot be changed.', 'Manual');
    INSERT INTO Questions (TopicId, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, Difficulty, Explanation, Source)
    VALUES (@t5, N'Given student = {"name": "Dorji", "age": 20}, how do you get the name?', N'student["name"]', N'student[0]', N'student.name', N'student("name")', 'A', 'Medium', N'A dictionary value is looked up using its key in square brackets.', 'Manual');
END
GO

SELECT t.Title, COUNT(q.QuestionId) AS Questions
FROM Topics t LEFT JOIN Questions q ON q.TopicId = t.TopicId
GROUP BY t.Title, t.SortOrder ORDER BY t.SortOrder;


After the summary, add a self-test section, exactly in this shape:
<div class="quiz"><h2>Test yourself</h2>
<details><summary>1. question</summary><p>answer</p></details>
<details><summary>2. question</summary><p>answer</p></details>
...
</div>

Quiz rules:
- Cover the whole page: at least one question for every h2 section above, and more for big sections. Usually 8 to 15 questions in total.
- Number the questions 1, 2, 3 inside the <summary> text.
- Prefer "why" and "how" questions over plain "what is" questions, and mix in one or two that ask to apply the idea to an example.
- Each answer is short (one to three sentences, or a short list) and uses only facts from the page. Inside the answer you may use p, ul, li, strong, code.
- Allowed extra tags here: details, summary, and div class="quiz". Do not use the open attribute; every answer starts hidden.

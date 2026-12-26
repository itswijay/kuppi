
Diagrams: never draw a diagram with text characters (+, -, |, arrows) inside <pre>. Draw every diagram with these HTML blocks only, exactly where the topic part says to put it. Translate the text inside them into the same casual Sinhala, keep English names and terms as they are, and keep each box short (a title and one or two lines).

Layout diagram (boxes in a grid: page layouts, screen areas, parts of a system). The class on the outer div sets the columns: cols-1, cols-2, cols-3, cols-1-2 (narrow left, wide right) or cols-2-1. Add "wide" to a box to make it span the full width. Colour a box with c1 (blue), c2 (orange), c3 (green) or c4 (pink):
<div class="layout cols-1-2">
<div class="area c2"><h3>Left box title</h3><p>short text</p></div>
<div class="area c1"><h3>Right box title</h3><p>short text</p></div>
<div class="area wide c3"><h3>Bottom box title</h3><p>short text</p></div>
</div>

Flow diagram (steps in order, joined by arrows, numbered automatically):
<div class="flow">
<div class="step"><h3>Step name</h3><p>what happens</p></div>
<div class="step"><h3>Step name</h3><p>what happens</p></div>
</div>

Use the exact class names given. Inside a box or step, use only h3, p, ul, li, strong, em, code.

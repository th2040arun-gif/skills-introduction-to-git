#!/bin/sh
# Completes the hands-on parts of the GitHub Skills "Introduction to Git" exercise.
# Run inside the exercise codespace terminal. Waits between steps so Mona can check each one.
set -e
export GIT_PAGER=cat
WAIT=90
pause() { echo ">>> Waiting ${WAIT}s for Mona to check step $1..."; sleep $WAIT; }

# Step 1: Git identity
git config --global user.name "Tharun"
git config --global user.email "th2040arun-gif@users.noreply.github.com"
git config --global --list
pause 1

# Step 2: Initialize repo and first commits
cd /workspaces/stack-overflown
git init -b main
git add src/*
git commit -m "Initial commit"
printf '# Stack Overflown\n\nOrganize the falling blocks into the current debug pattern before the stack overflows! ⏳\n' > README.md
git add README.md
git commit -m "Start game documentation"
printf '\n## How to Develop\n\n- `index.html` - the game container for playing\n- `index.js` - the primary game logic\n- `patterns.js` - the error patterns to match during gameplay\n- `style.css` - the game formatting and styling\n' >> README.md
git add README.md
git commit -m "Start developer docs"
pause 2

# Step 3: Explore history
git log --oneline
FIRST=$(git rev-list --max-parents=0 HEAD)
git checkout "$FIRST"
git checkout main
pause 3

# Step 4: View differences
sed -i '21s/<h3>Score<\/h3>/<h3>Current Score<\/h3>/' src/index.html
sed -i '23s/.*/          <h3>High Score<\/h3>\n          <div class="high-score" id="high-score">0<\/div>/' src/index.html
git diff src/index.html
git add src/index.html
git commit -m "Add element for showing high score"
sed -i '6s/.*/      [0, 1, 1, 1, 0],/;7s/.*/      [0, 1, 0, 1, 0],/;8s/.*/      [0, 1, 1, 1, 0],/;9s/.*/      [0, 0, 1, 0, 0],/;10s/.*/      [0, 0, 1, 0, 0],/' src/patterns.js
git diff src/patterns.js
git add src/patterns.js
git commit -m "Make null pointer pattern easier to complete"
pause 4

# Step 5: Branching and merging
git branch fix-incomplete-high-score
git checkout fix-incomplete-high-score
sed -i 's/^let score = 0;$/let score = 0;\nlet highScore = 0;/' src/index.js
git add src/index.js
git commit -m "Add new variable for tracking high score"
sed -i 's/^  \/\/ Set initial target pattern$/  \/\/ Load high score from localStorage\n  highScore = parseInt(localStorage.getItem("stackOverflownHighScore")) || 0;\n  document.getElementById("high-score").textContent = highScore;\n\n  \/\/ Set initial target pattern/' src/index.js
git add src/index.js
git commit -m "Add loading of stored high score"
sed -i 's/^  document.getElementById("score").textContent = score;$/  document.getElementById("score").textContent = score;\n  if (score > highScore) {\n    highScore = score;\n    document.getElementById("high-score").textContent = highScore;\n    localStorage.setItem("stackOverflownHighScore", highScore);\n  }/' src/index.js
git add src/index.js
git commit -m "Add logic to keep track of highest score"
git checkout main
git merge --no-ff fix-incomplete-high-score -m "Fix high score tracker"
git branch --delete fix-incomplete-high-score
sleep 30

git checkout -b add-level-counter
sed -i 's/^\(.*\)<div class="high-score" id="high-score">0<\/div>$/&\n\1<h3>Level<\/h3>\n\1<div class="score" id="level">1<\/div>/' src/index.html
git add src/index.html
git commit -m "Add element to display current level"
sed -i 's/^let highScore = 0;$/let highScore = 0;\nlet level = 1;\nlet patternsCleared = 0;/' src/index.js
git add src/index.js
git commit -m "Add variables for level and clear counter"
sed -i 's/^        score += 100;$/        score += 100;\n        patternsCleared++;\n        if (patternsCleared % 5 === 0) {\n          level++;\n          dropInterval = Math.max(200, 1000 - (level - 1) * 100);\n          document.getElementById("level").textContent = level;\n        }/' src/index.js
git add src/index.js
git commit -m "Add logic to calculate level"
git checkout main
git merge add-level-counter
git branch --delete add-level-counter
git log --all --graph --oneline
echo ">>> All done. Check the exercise issue for Mona's feedback."

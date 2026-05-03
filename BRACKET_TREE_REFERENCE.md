# Bracket Tree Math Reference

## Single Elimination Bracket Structure

```
TOURNAMENT WITH 8 PLAYERS - 3 ROUNDS

Indices 0-7: Round 1 (8 matches)
Indices 8-11: Round 2 (4 matches)
Indices 12-13: Round 3 (2 matches)
Index 14: Finals (1 match)

Tree visualization:
                        [14]←────────────────────Final Match
                        /  \
                      /      \
                  [12]←────[13]
                 /  \      /  \
              [8]  [9]  [10] [11]
             / \   / \   / \   / \
           [0][1][2][3][4][5][6][7]  Round 1
```

## Mathematical Relationships

### Parent-Child Relationships
For match at index N:
- **Parent index** = N ~/ 2 (integer division)
- **Left child** = N * 2
- **Right child** = N * 2 + 1

### Examples:
```
Match 0 → Parent = 0 ~/ 2 = 0 (itself, edge case)
Match 1 → Parent = 1 ~/ 2 = 0 ✓
Match 2 → Parent = 2 ~/ 2 = 1 ✓
Match 3 → Parent = 3 ~/ 2 = 1 ✓
Match 4 → Parent = 4 ~/ 2 = 2 ✓
Match 5 → Parent = 5 ~/ 2 = 2 ✓
Match 8 → Parent = 8 ~/ 2 = 4 ✓
Match 9 → Parent = 9 ~/ 2 = 4 ✓
Match 10 → Parent = 10 ~/ 2 = 5 ✓
Match 11 → Parent = 11 ~/ 2 = 5 ✓
```

## Slot Detection

For match at index N in the parent match:
- **Is top slot (playerA)** = N % 2 == 0 → goes to parent's playerAId
- **Is bottom slot (playerB)** = N % 2 == 1 → goes to parent's playerBId

### Examples:
```
Match 0: 0 % 2 = 0 → TOP SLOT (parent's playerA)
Match 1: 1 % 2 = 1 → BOTTOM SLOT (parent's playerB)
Match 2: 2 % 2 = 0 → TOP SLOT (parent's playerA)
Match 3: 3 % 2 = 1 → BOTTOM SLOT (parent's playerB)
Match 4: 4 % 2 = 0 → TOP SLOT (parent's playerA)
Match 5: 5 % 2 = 1 → BOTTOM SLOT (parent's playerB)
Match 8: 8 % 2 = 0 → TOP SLOT (parent's playerA)
Match 9: 9 % 2 = 1 → BOTTOM SLOT (parent's playerB)
```

## Advancement Logic Flow

```
Score Update
    ↓
Calculate winning score = bestOfSeries.maxScore
    ↓
Re-evaluate winner:
  if (scoreA >= winning) → playerAId wins
  else if (scoreB >= winning) → playerBId wins
  else → no winner
    ↓
Call _handleBracketAdvancement(currentIndex, oldWinner, newWinner)
    ├─ Calculate: parentIndex = currentIndex ~/ 2
    ├─ Validate: parent exists & is next round
    ├─ Slot: isTop = currentIndex % 2 == 0
    ├─ IF newWinner != null:
    │   └─ if (isTop) parent.playerAId = winner
    │   └─ else parent.playerBId = winner
    ├─ IF oldWinner != null AND newWinner == null:
    │   ├─ if (isTop) parent.playerAId = null; parent.scoreA = 0
    │   ├─ else parent.playerBId = null; parent.scoreB = 0
    │   └─ parent.winnerId = null
    └─ IF cascading needed:
        └─ Recursively call for parent match
```

## Revocation Cascade Example

```
Initial State:
Match 0: [Alice, Bob] → Winner: Alice → Match 8: [Alice, (TBD)]
Match 8: [Alice, Dave] → Winner: Alice → Match 12: [Alice, (TBD)]
Match 12: [Alice, Carol] → Winner: Alice → Match 14: [Alice, Finals]

User edits Match 0 score: Alice loses
    ↓
_handleBracketAdvancement(0, Alice, null)
  → Match 8: [null, (TBD)], winnerId = null
  → Cascade! oldWinner=Alice, newWinner=null
    ↓
_handleBracketAdvancement(8, Alice, null)
  → Match 12: [null, Carol], winnerId = null
  → Cascade! oldWinner=Alice, newWinner=null
    ↓
_handleBracketAdvancement(12, Alice, null)
  → Match 14: [null, Finals], winnerId = null
  → Done! (Finals unfilled)

Final State:
Match 0: [Alice, Bob] → Winner: null ✓
Match 8: [(TBD), (TBD)] → Winner: null ✓
Match 12: [(TBD), Carol] → Winner: null ✓
Match 14: [(TBD), Finals] → Winner: null ✓
```

## Advancement Example

```
Initial State:
Match 0: [Alice, Bob] → Winner: null
Match 8: [(TBD), (TBD)] → Winner: null

User edits Match 0 score: Alice wins
    ↓
_handleBracketAdvancement(0, null, Alice)
  → currentIndex=0, isTop=(0%2==0)=true
  → parent.playerAId = Alice ✓
    ↓
Final State:
Match 0: [Alice, Bob] → Winner: Alice ✓
Match 8: [Alice, (TBD)] → Winner: null ✓
```

## Edge Cases & Special Cases

### Case 1: Score edited above winning score
```
Winning score = 3
User edits to 5
Check: 5 >= 3 ✓ → Winner set correctly
(Using >= instead of == ensures this works)
```

### Case 2: Score edited to exact winning score
```
Winning score = 3
User edits to 3
Check: 3 >= 3 ✓ → Winner set correctly
```

### Case 3: Multiple matches in same slot
```
Match 0, Match 2, Match 4 all want top slot of their parents
Match 0 % 2 = 0 ✓ TOP
Match 2 % 2 = 0 ✓ TOP  
Match 4 % 2 = 0 ✓ TOP
(Correct - all even indices are top slots)
```

## Quick Reference Table

| Index | % 2 | Slot | Parent | Parent Slot |
|-------|-----|------|--------|-------------|
| 0 | 0 | TOP | 0~2=0 | playerA |
| 1 | 1 | BOT | 1~2=0 | playerB |
| 2 | 0 | TOP | 2~2=1 | playerA |
| 3 | 1 | BOT | 3~2=1 | playerB |
| 4 | 0 | TOP | 4~2=2 | playerA |
| 5 | 1 | BOT | 5~2=2 | playerB |
| 6 | 0 | TOP | 6~2=3 | playerA |
| 7 | 1 | BOT | 7~2=3 | playerB |
| 8 | 0 | TOP | 8~2=4 | playerA |
| 9 | 1 | BOT | 9~2=4 | playerB |
| 10 | 0 | TOP | 10~2=5 | playerA |
| 11 | 1 | BOT | 11~2=5 | playerB |

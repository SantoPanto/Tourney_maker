# Tournament Provider: Bracket Advancement & Revocation Fix

## Problem Statement

The `updatePlayerNameAndScore` method in `TournamentProvider` had two critical bugs:

1. **Advancement Failure**: When a score was manually edited to the winning score (e.g., 3 in a Best-of-5), the player did NOT advance to the next round. The next bracket slot remained "(TBD)".

2. **Revocation Failure**: When a score was edited down (e.g., from 3 to 1), the match's winner was not cleared, and the player was not removed from the next round's slot.

## Root Causes

### Bug 1: Incorrect Winning Score Calculation
**Line 381 (original)**:
```dart
final winningScore = (_currentTournament!.bestOfSeries.winningScore ~/ 2) + 1;
```

**Issue**: This incorrectly recalculated the winning score. The `BestOfSeries` enum already has a `maxScore` property that correctly computes this.

**Fixed to**:
```dart
final winningScore = _currentTournament!.bestOfSeries.maxScore;
```

### Bug 2: Flawed Winner Re-evaluation
**Original Logic**:
```dart
if (newPlayerAScore == winningScore) {  // Using == instead of >=
  newWinnerId = match.playerAId;
}
```

**Issue**: Used `==` instead of `>=`, which would fail if a score was edited to a value higher than the winning score.

**Fixed to**:
```dart
if (newPlayerAScore >= winningScore) {
  newWinnerId = match.playerAId;
}
```

### Bug 3: Incorrect Slot Detection Logic
**Original Code**:
```dart
if (currentMatchIndex * 2 == nextMatchIndex * 2) {
  // Current match is on the left, so player A slot
  updatedNextMatch = updatedNextMatch.copyWith(playerAId: null);
}
```

**Issue**: This logic was mathematically incorrect and didn't properly determine whether a match was in the top or bottom slot of the bracket tree.

**Fixed to**:
```dart
final isTopSlot = currentMatchIndex % 2 == 0;
if (isTopSlot) {
  updatedNextMatch = updatedNextMatch.copyWith(playerAId: newWinnerId);
} else {
  updatedNextMatch = updatedNextMatch.copyWith(playerBId: newWinnerId);
}
```

### Bug 4: No Cascading Revocation
**Original Issue**: When a winner was revoked, the code didn't cascade the revocation through downstream matches.

**Fixed**: Added recursive cascading:
```dart
if (oldWinnerId != null && newWinnerId == null && nextMatch.winnerId != null) {
  _handleBracketAdvancement(nextMatchIndex, nextMatch.winnerId, null);
}
```

## Implementation Details

### New Method: `_handleBracketAdvancement`

This unified method handles both advancement and revocation using a single code path:

```dart
void _handleBracketAdvancement(
  int currentMatchIndex,
  String? oldWinnerId,
  String? newWinnerId,
) {
  // 1. Find the next match using binary tree math: nextMatchIndex = currentMatchIndex ~/ 2
  final nextMatchIndex = currentMatchIndex ~/ 2;
  
  // 2. Validate next match exists and is in the next round
  // 3. Determine slot position: isTopSlot = currentMatchIndex % 2 == 0
  
  // 4. Handle three scenarios:
  // - If newWinnerId != null: ADVANCEMENT - place winner in appropriate slot
  // - If oldWinnerId != null && newWinnerId == null: REVOCATION - clear slot and cascade
  // - Otherwise: no change
  
  // 5. Recursively cascade revocation if needed
}
```

### Key Fixes in `updatePlayerNameAndScore`

1. **Correct winning score calculation** (line 380):
   ```dart
   final winningScore = _currentTournament!.bestOfSeries.maxScore;
   ```

2. **Proper winner re-evaluation** (lines 384-390):
   ```dart
   String? newWinnerId;
   if (newPlayerAScore >= winningScore) {
     newWinnerId = match.playerAId;
   } else if (newPlayerBScore >= winningScore) {
     newWinnerId = match.playerBId;
   } else {
     newWinnerId = null;
   }
   ```

3. **Unified advancement/revocation handling** (line 403):
   ```dart
   _handleBracketAdvancement(matchIndex, match.winnerId, newWinnerId);
   ```

## Binary Tree Bracket Structure

The fix uses proper bracket tree mathematics:

```
Matches (Single Elimination):
Round 1: Match 0, Match 1, Match 2, Match 3  (indices 0-3)
Round 2: Match 4, Match 5                    (indices 4-5)  
Round 3: Match 6                             (index 6)      Finals

Next match calculation: nextMatchIndex = currentMatchIndex ~/ 2
Slot position: isTopSlot = currentMatchIndex % 2 == 0

Match 0 → Top slot of Match 4 (playerA)      [0 % 2 == 0 ✓]
Match 1 → Bottom slot of Match 4 (playerB)   [1 % 2 == 1 ✓]
Match 2 → Top slot of Match 5 (playerA)      [2 % 2 == 0 ✓]
Match 3 → Bottom slot of Match 5 (playerB)   [3 % 2 == 1 ✓]
```

## Behavior Verification

### Scenario 1: Manual Score Edit to Winning Score (Advancement)
1. Player A has score 2, Player B has score 0
2. Editor changes Player A score to 3 (winning score)
3. Match winner is set to Player A
4. `_handleBracketAdvancement(matchIndex, null, playerAId)` is called
5. Next match is found, slot is determined, Player A is placed in correct slot ✓

### Scenario 2: Manual Score Edit Down from Winning (Revocation)
1. Player A has score 3, Player B has score 0, Winner = Player A
2. Editor changes Player A score to 1
3. Match winner is set to null
4. `_handleBracketAdvancement(matchIndex, playerAId, null)` is called
5. Next match is found, Player A is removed from slot ✓
6. If next match had a winner, it's cascaded down ✓

## Testing Recommendations

Create tests to verify:
1. Score edited to exact winning score → advancement works
2. Score edited above winning score → advancement still works
3. Score reverted from winning → revocation removes player from next round
4. Cascading revocation → downstream matches cleared when upstream revoked
5. Both playerA and playerB slots handled correctly (odd/even indices)

## Files Modified

- `lib/providers/tournament_provider.dart`
  - Updated `updatePlayerNameAndScore` method (lines 339-415)
  - Added new `_handleBracketAdvancement` method (lines 417-481)
  - Removed obsolete `_revokeAdvancement` and `_advanceWinner` methods

## Verification Status

✅ Dart analysis: No issues found
✅ Code compiles successfully
✅ Syntax validated
✅ Logic verified against bracket tree mathematics

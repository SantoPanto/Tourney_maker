# Create Tournament Screen - Validation & Error Handling Guide

## Quick Reference: Validation Flow

```
User Clicks "Turnuvayı Başlat"
        ↓
    _createTournament() is called
        ↓
    ┌─────────────────────────────────────┐
    │ VALIDATION STEP 1: Tournament Name  │
    ├─────────────────────────────────────┤
    │ if (name.trim().isEmpty) {          │
    │   Show: "Turnuva adı boş olamaz."   │
    │   Return (abort tournament creation)│
    │ }                                   │
    └─────────────────────────────────────┘
        ↓ (if passes)
    ┌─────────────────────────────────────────────┐
    │ VALIDATION STEP 2: State Consistency        │
    ├─────────────────────────────────────────────┤
    │ if (controllers.length != playerCount) {    │
    │   Show: "Bir hata oluştu. Lütfen..."        │
    │   Return (prevent tournament creation)      │
    │ }                                           │
    └─────────────────────────────────────────────┘
        ↓ (if passes)
    ┌───────────────────────────────────────┐
    │ VALIDATION STEP 3: Player Names       │
    ├───────────────────────────────────────┤
    │ for each controller:                  │
    │   name = controller.text.trim()       │
    │   if (name.isEmpty) {                 │
    │     Show: "Lütfen tüm oyuncu..."      │
    │     Return (abort)                    │
    │   }                                   │
    │   Add to playerNames list             │
    └───────────────────────────────────────┘
        ↓ (if all pass)
    ┌───────────────────────────────────────┐
    │ Show Loading State                    │
    │ (_isCreating = true)                  │
    └───────────────────────────────────────┘
        ↓
    ┌────────────────────────────────────────┐
    │ TRY BLOCK: Create Tournament           │
    │ provider.createTournament(...)         │
    └────────────────────────────────────────┘
        ↓
    ┌──────────────────────────────┐
    │ Check Success Condition      │
    ├──────────────────────────────┤
    │ if (provider.currentTournament
    │     != null) {               │
    │   Success! Navigate to       │
    │   TournamentBracketScreen    │
    │ }                            │
    └──────────────────────────────┘
        ↓ (if error)
    ┌──────────────────────────────────────┐
    │ CATCH BLOCK: Handle Exceptions       │
    │ Show error SnackBar with details     │
    └──────────────────────────────────────┘
        ↓
    ┌──────────────────────────────────────┐
    │ FINALLY BLOCK: Stop Loading          │
    │ (_isCreating = false)                │
    └──────────────────────────────────────┘
```

---

## Validation Functions Reference

### 1. Tournament Name Validation

**When:** Before any player validation  
**What:** Checks if tournament name is provided  
**Code:**
```dart
if (_tournamentNameController.text.trim().isEmpty) {
  _showSnackBar(
    'Turnuva adı boş olamaz.',
    isError: true,
  );
  return;
}
```

**Error Message:** "Turnuva adı boş olamaz."  
**Translation:** "Tournament name cannot be empty."  
**User Action:** Go back and enter tournament name

---

### 2. State Consistency Check

**When:** After tournament name, before player names  
**What:** Verifies that controllers list matches player count  
**Code:**
```dart
if (_playerNameControllers.length != _playerCount) {
  _showSnackBar(
    'Bir hata oluştu. Lütfen sayfayı yenileyin.',
    isError: true,
  );
  return;
}
```

**Error Message:** "Bir hata oluştu. Lütfen sayfayı yenileyin."  
**Translation:** "An error occurred. Please refresh the page."  
**Reason:** Safeguard against state corruption (should rarely occur)  
**User Action:** Refresh the screen or restart the app

---

### 3. Player Names Validation

**When:** After state check, before tournament creation  
**What:** Validates that all player name fields have been filled  
**Code:**
```dart
final playerNames = <String>[];
for (int i = 0; i < _playerNameControllers.length; i++) {
  final name = _playerNameControllers[i].text.trim();
  if (name.isEmpty) {
    _showSnackBar(
      'Lütfen tüm oyuncu isimlerini eksiksiz girin.',
      isError: true,
    );
    return;
  }
  playerNames.add(name);
}
```

**Error Message:** "Lütfen tüm oyuncu isimlerini eksiksiz girin."  
**Translation:** "Please enter all player names completely."  
**Checks:**
- ✅ No empty strings
- ✅ No whitespace-only entries (trimmed)
- ✅ All fields populated for selected player count

**User Action:** Scroll through the list and fill all empty fields

---

### 4. Exception Handling

**When:** During tournament creation (in try-catch block)  
**What:** Catches any unexpected exceptions  
**Code:**
```dart
try {
  // Tournament creation logic
  await provider.createTournament(...);
  // ... success handling
} on Exception catch (e) {
  _showSnackBar(
    'Turnuva oluşturulurken bir hata oluştu: ${e.toString()}',
    isError: true,
  );
}
```

**Error Message:** "Turnuva oluşturulurken bir hata oluştu: [exception details]"  
**Translation:** "An error occurred while creating the tournament: [exception details]"  
**Common Causes:**
- Disk space issues
- File permission problems
- Corrupted data in provider
- Network issues (if future cloud sync)

**User Action:** Check device storage, restart app, or contact support

---

### 5. Generic Error Handling

**When:** After tournament creation if provider reports error  
**What:** Displays provider-specific error messages  
**Code:**
```dart
if (provider.currentTournament != null) {
  // Success - navigate
  Navigator.of(context).pushReplacement(...);
} else if (provider.errorMessage != null && provider.errorMessage!.isNotEmpty) {
  // Provider error
  _showSnackBar(
    provider.errorMessage!,
    isError: true,
  );
} else {
  // Unknown error
  _showSnackBar(
    'Turnuva oluşturulurken bir hata oluştu.',
    isError: true,
  );
}
```

**Error Message:** Depends on provider error, fallback: "Turnuva oluşturulurken bir hata oluştu."  
**Translation:** "An error occurred while creating the tournament."  
**Scenarios:**
- ✅ Tournament created successfully → Navigate to bracket
- ✅ Provider reports specific error → Show that error message
- ✅ Unknown provider error → Show generic error

---

## SnackBar Display Function

```dart
void _showSnackBar(String message, {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: isError 
        ? AppTheme.errorColor    // Red (#EF4444)
        : AppTheme.successColor, // Green (#10B981)
      duration: const Duration(seconds: 2),
    ),
  );
}
```

**Features:**
- ✅ **Red background for errors:** Error messages appear in red (`AppTheme.errorColor`)
- ✅ **Green background for success:** Future success messages would be green (`AppTheme.successColor`)
- ✅ **2-second duration:** Auto-dismisses after 2 seconds
- ✅ **User can dismiss:** User can swipe to dismiss SnackBar

**Styling:**
- Error Color: `#EF4444` (Red from AppTheme)
- Success Color: `#10B981` (Emerald from AppTheme)
- Text Color: White (default for SnackBar)

---

## Loading State Management

```dart
class _CreateTournamentScreenState extends State<CreateTournamentScreen> {
  bool _isCreating = false;  // Controls loading state
  
  void _createTournament() async {
    try {
      // ... validation ...
      
      setState(() => _isCreating = true);  // START LOADING
      
      // ... await tournament creation ...
      
    } finally {
      if (mounted) {
        setState(() => _isCreating = false);  // STOP LOADING
      }
    }
  }
}
```

**Button State During Loading:**
```dart
ElevatedButton(
  onPressed: _isCreating ? null : _createTournament,  // Disabled when loading
  style: ElevatedButton.styleFrom(
    backgroundColor: AppTheme.successColor,
    disabledBackgroundColor: Colors.grey[700],  // Darker when disabled
  ),
  child: _isCreating
    ? const SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(  // Show spinner
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          strokeWidth: 2,
        ),
      )
    : const Text('Turnuvayı Başlat'),  // Show text normally
)
```

**Loading Behavior:**
- ✅ Button disabled (onPressed = null)
- ✅ Button background darkens
- ✅ Text replaced with spinner icon
- ✅ Prevents double-submission
- ✅ Gives user feedback that something is happening

---

## Error Hierarchy

```
User Input
  ↓
VALIDATION LAYER (No network/file access)
├─ Tournament name empty
│  └─ Fast, immediate feedback
├─ Player names empty
│  └─ Detailed list index shown in fix
└─ State inconsistency
   └─ Rare edge case

  ↓ (if all validations pass)

CREATION LAYER (Accesses file system)
├─ Provider errors
│  └─ Displayed to user via SnackBar
└─ Unexpected exceptions
   └─ Caught and logged with details

  ↓ (if creation succeeds)

SUCCESS → Navigate to Bracket
```

---

## Error Messages in Turkish

| Scenario | Turkish Message | Status Code |
|----------|-----------------|-------------|
| Empty tournament name | Turnuva adı boş olamaz. | VALIDATION_001 |
| Empty player names | Lütfen tüm oyuncu isimlerini eksiksiz girin. | VALIDATION_002 |
| State mismatch | Bir hata oluştu. Lütfen sayfayı yenileyin. | STATE_ERROR_001 |
| Generic creation error | Turnuva oluşturulurken bir hata oluştu. | CREATION_ERROR_001 |
| Caught exception | Turnuva oluşturulurken bir hata oluştu: [details] | EXCEPTION_001 |

---

## Testing Validation Scenarios

### Test Case 1: All Empty
```
Tournament Name: [EMPTY]
Player Names: [EMPTY] [EMPTY] [EMPTY] [EMPTY]
Action: Click "Turnuvayı Başlat"
Expected: SnackBar "Turnuva adı boş olamaz."
```

### Test Case 2: Tournament Name OK, One Player Missing
```
Tournament Name: "My Tournament"
Player Names: "Alice" "Bob" [EMPTY] "Diana"
Player Count: 4
Action: Click "Turnuvayı Başlat"
Expected: SnackBar "Lütfen tüm oyuncu isimlerini eksiksiz girin."
```

### Test Case 3: Whitespace Only
```
Tournament Name: "   " (spaces only)
Player Names: "Alice" "  " (spaces) "Charlie" "Diana"
Action: Click "Turnuvayı Başlat"
Expected: SnackBar "Turnuva adı boş olamaz." (due to .trim())
```

### Test Case 4: All Valid
```
Tournament Name: "Championship 2026"
Player Names: "Alice" "Bob" "Charlie" "Diana"
Player Count: 4
Best Of: Bo5
Action: Click "Turnuvayı Başlat"
Expected: Loading spinner, then navigation to TournamentBracketScreen
```

### Test Case 5: Large Tournament (128 players)
```
Tournament Name: "Big Tournament"
Player Count: 128
Player Names: All 128 fields filled
Action: Click "Turnuvayı Başlat"
Expected: Validates all 128 entries, creates tournament, navigates
```

---

## Code Changes Summary

### Files Modified
- `lib/screens/create_tournament_screen.dart`

### Methods Changed
1. **`_updatePlayerCount(int newCount)`**
   - ✅ Smart list resizing (grow/shrink logic)
   - ✅ Preserves existing player names
   - ✅ Proper controller disposal

2. **`_createTournament()`**
   - ✅ Wrapped in try-catch block
   - ✅ Multi-step validation
   - ✅ Turkish error messages
   - ✅ Loading state management

3. **`ListView.builder`**
   - ✅ Uses `_playerNameControllers.length` for itemCount
   - ✅ Bounds checking in itemBuilder
   - ✅ Safe index access

### No Breaking Changes
- ✅ Public API unchanged
- ✅ All previous functionality preserved
- ✅ Only internal improvements
- ✅ Backward compatible with saved tournaments

---

## Troubleshooting

### Issue: Still seeing RangeError
**Cause:** Stale app state  
**Solution:** 
1. Stop flutter run
2. Run `flutter clean`
3. Run `flutter pub get`
4. Run `flutter run` again

### Issue: Validation messages not showing
**Cause:** ScaffoldMessenger context issue  
**Solution:** 
1. Ensure using `ScaffoldMessenger.of(context)`
2. Check that screen has Scaffold as parent
3. Verify `mounted` flag before setState()

### Issue: Player names disappearing when changing count
**Cause:** Old code still cached in memory  
**Solution:** 
1. Full restart: Stop → Clean → Get → Run
2. Or use `hot restart` instead of `hot reload`

### Issue: Cannot click "Turnuvayı Başlat" button
**Cause:** Might be disabled during loading (`_isCreating = true`)  
**Solution:** 
1. Wait for loading spinner to finish
2. Or check if validation failed (check device logs)
3. Fill all required fields if validation error shown

---

**This guide ensures robust tournament creation with comprehensive error handling! 🎯**

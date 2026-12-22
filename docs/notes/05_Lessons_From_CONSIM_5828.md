# 05 — Lessons Learned from Writing CONSIM-5828

> **Test:** Inline Error Validation For Dialog Boxes
> **Date:** June 2026
> **Status:** All 20 steps passing ✅

---

## 1. The Golden Rule: Wait vs Assert

The #1 mistake made repeatedly — using the wrong keyword after an action.

```mermaid
flowchart LR
    A[Action: Type / Click / Press Keys] --> B[Wait Until Element Is Visible]
    B --> C[Element Should Be Visible]
    B --> D[Element Text Should Be]
    
    style A fill:#ff9800,color:#000
    style B fill:#2196f3,color:#fff
    style C fill:#4caf50,color:#fff
    style D fill:#4caf50,color:#fff
```

| Keyword | When to use | Behavior |
|---------|------------|----------|
| `Wait Until Element Is Visible` | After an **action** that changes UI | Retries for `timeout` seconds |
| `Element Should Be Visible` | When element is **already there** | Checks once, fails immediately |
| `Wait Until Element Is Not Visible` | After closing/dismissing something | Retries until gone |
| `Element Should Not Be Visible` | Confirm something **stayed gone** | Checks once |

### Pattern
```robot
# ✅ CORRECT — action then wait
Input Text    ${locator}    hello
Sleep         1s
Wait Until Element Is Visible    //label[@class='label-error']    timeout=10s
Element Text Should Be           //label[@class='label-error']    Text cannot be empty

# ❌ WRONG — action then immediate assert
Input Text    ${locator}    hello
Element Should Be Visible    //label[@class='label-error']    # FAILS! Not rendered yet
```

---

## 2. Press Keys Syntax

`Press Keys` always needs **two arguments**: WHERE and WHAT.

```mermaid
flowchart LR
    subgraph "Press Keys"
        W[WHERE: element or ${None}] --> K[WHAT: key combo]
    end
    
    style W fill:#e91e63,color:#fff
    style K fill:#9c27b0,color:#fff
```

| WHERE | Meaning | Example |
|-------|---------|---------|
| `${None}` | Send to the whole page | `Press Keys  ${None}  CTRL+f` |
| `${locator}` | Send to specific element | `Press Keys  ${locator}  ENTER` |

### Common mistakes made
```robot
# ❌ Missing WHERE
Press Keys    ENTER

# ❌ Spaces in key combo
Press Keys    ${None}    Control + F

# ❌ Wrong keyword name
SeleniumLibrary.Keys    ${None}    F9
SeleniumLibrary.Press   Keys    ENTER

# ✅ Correct
SeleniumLibrary.Press Keys    ${None}    CTRL+f
SeleniumLibrary.Press Keys    ${locator}    CTRL+a    BACKSPACE
```

---

## 3. Variable Syntax — `${}` vs `[]`

```
${CCIDE_Locators}[find_a_program][find_input]
 ↑               ↑               ↑
 ${ } wraps      [ ] first       [ ] second
 the variable    level key       level key
```

### Mistakes made
```robot
# ❌ Brackets swapped
$[CCIDE_Locators]{find_a_program}[find_input]

# ❌ Missing closing bracket
${logic_xpath

# ✅ Correct
${CCIDE_Locators}[find_a_program][find_input]
```

---

## 4. Keyword Quick Reference

```mermaid
graph TD
    subgraph "Actions"
        A1["Input Text<br/>WHERE  WHAT"]
        A2["Click Element<br/>WHERE"]
        A3["Double Click Element<br/>WHERE"]
        A4["Press Keys<br/>WHERE  WHAT"]
        A5["Clear Element Text<br/>WHERE"]
    end
    
    subgraph "Assertions"
        B1["Element Should Be Visible<br/>WHERE"]
        B2["Element Should Not Be Visible<br/>WHERE"]
        B3["Element Should Be Disabled<br/>WHERE"]
        B4["Element Should Be Enabled<br/>WHERE"]
        B5["Element Text Should Be<br/>WHERE  EXPECTED"]
    end
    
    subgraph "Waits"
        C1["Wait Until Element Is Visible<br/>WHERE  timeout=10s"]
        C2["Wait Until Element Is Not Visible<br/>WHERE  timeout=5s"]
    end
    
    style A1 fill:#ff9800,color:#000
    style A2 fill:#ff9800,color:#000
    style A3 fill:#ff9800,color:#000
    style A4 fill:#ff9800,color:#000
    style A5 fill:#ff9800,color:#000
    style B1 fill:#4caf50,color:#fff
    style B2 fill:#4caf50,color:#fff
    style B3 fill:#4caf50,color:#fff
    style B4 fill:#4caf50,color:#fff
    style B5 fill:#4caf50,color:#fff
    style C1 fill:#2196f3,color:#fff
    style C2 fill:#2196f3,color:#fff
```

---

## 5. UI State Verification via CSS Classes

The app doesn't add/remove elements to show state — it **adds/removes CSS classes** on existing elements.

### Error state on input field
```html
<!-- Error showing -->
<span class="k-textbox k-input prompt-dlg-text-input textbox-error ...">

<!-- No error -->
<span class="k-textbox k-input prompt-dlg-text-input ...">
```
XPath: `//span[contains(@class, 'textbox-error')]`

### Focus state (blue vs red underline)
```html
<!-- Focused (blue underline) -->
<span class="... textbox-error ... k-focus ...">

<!-- Not focused (red underline) -->
<span class="... textbox-error ...">  <!-- no k-focus -->
```

| State | XPath |
|-------|-------|
| Blue (focused + error) | `//span[contains(@class, 'textbox-error') and contains(@class, 'k-focus')]` |
| Red (not focused + error) | `//span[contains(@class, 'textbox-error') and not(contains(@class, 'k-focus'))]` |

### Tree item selection
```html
<!-- Selected -->
<span class="k-treeview-leaf k-selected">

<!-- Not selected -->
<span class="k-treeview-leaf">
```

### Error label
```html
<label class="label-error">Text cannot be empty</label>
```
XPath: `//label[@class='label-error']`

### Button disabled
```html
<button ... aria-disabled="true" disabled>
```
Keyword: `Element Should Be Disabled    //button[.//div[...]]`

---

## 6. Electron App Focus Gotchas

### Problem: Keyboard shortcuts don't work after closing a dialog
The app loses focus when a dialog closes. `CTRL+f` or `F9` won't register.

### Fix: Click something first
```robot
# ❌ Dialog closed → CTRL+f → nothing happens
Click Element    //img[@alt='prompt-dlg-close']
Sleep            2s
Press Keys       ${None}    CTRL+f    # App doesn't receive this!

# ✅ Click element to restore focus first
Click Element    //img[@alt='prompt-dlg-close']
Sleep            2s
Click Element    ${logic_xpath}        # Give app focus
Sleep            2s
Press Keys       ${None}    CTRL+f    # Now it works!
```

---

## 7. You Can't Clear What's Already Empty

```mermaid
flowchart LR
    A["Field opens EMPTY"] -->|"CTRL+a BACKSPACE"| B["Still empty<br/>No error triggered ❌"]
    C["Field opens EMPTY"] -->|"Type 'test'"| D["Field has text"]
    D -->|"CTRL+a BACKSPACE"| E["Field now empty<br/>Error triggered ✅"]
    
    style B fill:#f44336,color:#fff
    style E fill:#4caf50,color:#fff
```

```robot
# ❌ Field starts empty — clearing does nothing
Press Keys    ${locator}    CTRL+a    BACKSPACE
# No error appears!

# ✅ Type first, then clear
Input Text    ${locator}    test
Sleep         1s
Press Keys    ${locator}    CTRL+a    BACKSPACE
# Error: "Text cannot be empty"
```

---

## 8. Dialog Close/Reopen Pattern

Used for Find, Search & Replace, Rename, Prefix, Suffix — same pattern every time:

```robot
# Method 1: X button
Click Element                    //img[@alt='prompt-dlg-close']
Sleep                            2s
Wait Until Element Is Not Visible    ${dialog_title}    timeout=5s

# Method 2: Cancel button
Click Element                    ${cancel_locator}
Sleep                            2s
Wait Until Element Is Not Visible    ${dialog_title}    timeout=5s

# Method 3: Escape key
Press Keys                       ${None}    ESCAPE
Sleep                            2s
Wait Until Element Is Not Visible    ${dialog_title}    timeout=5s

# After any close — reopen and verify clean state
Click Element                    ${some_element}    # restore focus
Sleep                            2s
Press Keys                       ${None}    ${shortcut}
Sleep                            2s
Wait Until Element Is Visible    ${dialog_title}    timeout=10s
Element Should Not Be Visible   //label[@class='label-error']
```

---

## 9. Reusable XPaths Across Dialogs

These XPaths are **shared** across all 5 dialogs:

| What | XPath | Used in |
|------|-------|---------|
| Error label | `//label[@class='label-error']` | All dialogs |
| Close X button | `//img[@alt='prompt-dlg-close']` | All dialogs |
| Focused error | `//span[contains(@class, 'textbox-error') and contains(@class, 'k-focus')]` | All dialogs |
| Blurred error | `//span[contains(@class, 'textbox-error') and not(contains(@class, 'k-focus'))]` | All dialogs |
| Input field | `//input[@id='prompt-dlg-input']` | Find, Rename, Prefix, Suffix |

---

## 10. Debugging Failures

When a test fails:
1. Check `output.xml` — search for `status="FAIL"` with context
2. Look at the **screenshot** captured at failure (e.g., `selenium-screenshot-130.png`)
3. Think about the **state**: where is the cursor? Is a dialog open? Is the field empty?

### Common failure causes
| Error message | Likely cause |
|---|---|
| `Element '...' not found` | XPath is wrong or element doesn't exist |
| `Element '...' not visible after 10 seconds` | Timing issue, or action didn't trigger expected UI change |
| `"keys" argument can not be empty` | Missing WHERE argument in `Press Keys` |
| `keyword not found` | Typo in keyword name |

---

## Keyboard Shortcuts Used

| Shortcut | Action |
|----------|--------|
| `CTRL+f` | Open Find in Program |
| `F9` | Open Search & Replace |
| `ALT+r` | Rename Signal Globally |
| `ALT+SHIFT+6` | Add Prefix |
| `ALT+6` | Add Suffix |
| `CTRL+SHIFT+H` | Auto-populate signal names |
| `CTRL+a` | Select all text in field |
| `ESCAPE` | Close dialog |

---

## Teardown Tip

`[Teardown]` takes only **one** keyword. To run multiple:

```robot
# ❌ Only first runs
[Teardown]    Close Solution With Save
              Close All Browsers

# ✅ Chain with Run Keywords + AND
[Teardown]    Run Keywords    Close Solution With Save    AND    Close All Browsers
```

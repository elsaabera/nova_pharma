# 🚀 Quick Test Guide - Phase 3A Returns & Refunds

**Last Updated:** November 3, 2026  
**Status:** ✅ Ready for Testing

---

## Prerequisites

### 1. Login Credentials

```
Email: admin@pharmpos.com
Password: admin123
```

### 2. Test Data Required

- ✅ At least one invoice in the system
- ✅ Invoices should have products
- ✅ Recommended: Create 2-3 test invoices first

---

## 5-Minute Quick Test

### Test 1: Navigate to Returns (30 seconds)

```
1. Launch app: flutter run
2. Login with admin credentials
3. Click "Admin" section
4. Click "Returns & Refunds" in sidebar
5. ✅ Returns Management Page should open
```

**Expected Result:**

- Page loads successfully
- Shows "No returns available" OR list of returns
- "New Return" button visible
- Statistics cards showing zeros or data

---

### Test 2: Open Create Return (30 seconds)

```
1. On Returns Management Page
2. Click "New Return" button (top right)
3. ✅ Create Return Page should open
```

**Expected Result:**

- Page loads without errors
- Shows "1. Select Invoice" section
- Invoice dropdown visible
- No crash or error messages

---

### Test 3: Select Invoice (1 minute)

```
1. On Create Return Page
2. Click invoice dropdown
3. Select any invoice
4. ✅ Invoice details should appear
```

**Expected Result:**

- Dropdown shows invoices (ID, total, items)
- After selection, blue info box appears showing:
  - Invoice ID
  - Date
  - Customer name
  - Total amount
- Product list appears in "2. Select Items" section

---

### Test 4: Select Items (1 minute)

```
1. Check ☑ one or more items
2. Adjust quantity using [-] [+] buttons
3. Select return reason from dropdown
4. Observe restockable checkbox
```

**Expected Result:**

- Checkbox toggles correctly
- Selected item card turns green
- Quantity controls work
- Cannot exceed original quantity
- Return reason dropdown works
- Restockable checkbox toggles

---

### Test 5: Enter Return Details (1 minute)

```
1. Scroll to "3. Return Details"
2. Enter reason: "Test return for QA"
3. Add notes: "Testing the system"
4. Observe total amount
```

**Expected Result:**

- Text fields accept input
- Total return amount shows correct calculation
- Amount updates when items/quantities change

---

### Test 6: Select Refund Method (30 seconds)

```
1. Scroll to "4. Refund Method"
2. Select "Cash"
3. Observe description
```

**Expected Result:**

- Radio buttons work
- Only one method selected at a time
- Description shows for each method

---

### Test 7: Submit Return (1 minute)

```
1. Review all information
2. Click "Submit Return Request"
3. ✅ Return should be created
```

**Expected Result:**

- Success notification appears
- Returns back to Returns Management Page
- New return appears in the list
- Status shows "Pending"

---

### Test 8: View Return Details (30 seconds)

```
1. On Returns Management Page
2. Click on the return card you just created
3. ✅ Details dialog should open
```

**Expected Result:**

- Modal dialog opens
- Shows all return information
- Customer details visible
- Items list correct
- Timeline shows creation

---

### Test 9: Approve Return (30 seconds)

```
1. Find your test return
2. Click 3-dot menu (⋮) on the right
3. Click "Approve"
4. Confirm approval
```

**Expected Result:**

- Confirmation dialog appears
- After confirmation, status changes to "Approved"
- Success notification
- Statistics updated

---

### Test 10: Search & Filter (30 seconds)

```
1. Try search bar (enter invoice ID)
2. Try status filter dropdown
3. Clear filters
```

**Expected Result:**

- Search filters results in real-time
- Status filter works
- Clear filters shows all returns

---

## Expected Results Summary

### ✅ All Tests Pass If:

1. No crashes or errors
2. All navigation works
3. Create return workflow completes
4. Return appears in list
5. Details dialog shows correct info
6. Approve/reject works
7. Search/filter works
8. Statistics update

### ❌ Test Fails If:

1. App crashes
2. Error messages appear
3. Cannot select invoice
4. Cannot submit return
5. Return not saved
6. Details dialog empty
7. Approve/reject doesn't work

---

## Common Issues & Solutions

### Issue: "No invoices available"

**Solution:** Create an invoice first through POS

### Issue: Submit button disabled

**Solution:** Check:

- ☑ Invoice selected
- ☑ At least one item selected
- ☑ Return reason entered (in step 3)

### Issue: Cannot find return

**Solution:**

- Clear search
- Check status filter (try "All")
- Refresh page

---

## Advanced Testing (Optional)

### Test Complex Return

```
1. Select invoice with multiple items
2. Select 3+ items
3. Different quantities per item
4. Different reasons per item
5. Mix of restockable/non-restockable
6. Submit and verify
```

### Test Reject Workflow

```
1. Create new return
2. Click 3-dot menu → Reject
3. Enter reason: "Invalid return request"
4. Confirm rejection
5. Verify status = "Rejected"
```

### Test Edge Cases

```
1. Select item with quantity = 1
2. Try to decrease below 1 (should not allow)
3. Try to increase above purchased quantity (should not allow)
4. Submit without reason (button should be disabled)
```

---

## Performance Testing

### Load Test

```
1. Create 10 returns
2. Observe list performance
3. Test search with many results
4. Test filtering
```

**Expected:** Should remain responsive

---

## Mobile Testing

### Responsive Design

```
1. Resize browser to mobile width (375px)
2. Test all workflows
3. Verify layout adapts
4. Check scrolling
```

**Expected:** All features work on mobile

---

## Test Checklist

### Basic Functionality ✅

- [ ] App launches
- [ ] Login works
- [ ] Navigate to Returns page
- [ ] Open Create Return page
- [ ] Select invoice
- [ ] Select items
- [ ] Submit return
- [ ] View details
- [ ] Approve return
- [ ] Search works
- [ ] Filter works

### UI/UX ✅

- [ ] Professional appearance
- [ ] No layout issues
- [ ] Icons display correctly
- [ ] Colors appropriate
- [ ] Text readable
- [ ] Buttons clear
- [ ] Empty states work
- [ ] Loading states work

### Data Accuracy ✅

- [ ] Invoice details correct
- [ ] Items list correct
- [ ] Amounts calculated correctly
- [ ] Status changes reflected
- [ ] Statistics accurate
- [ ] Timeline accurate

---

## Reporting Issues

### Information to Provide

1. **What you did:** Step-by-step actions
2. **What happened:** Actual result
3. **What you expected:** Expected result
4. **Screenshots:** If UI issue
5. **Console logs:** If error occurred

### Example Bug Report

```
Title: Create Return button not working

Steps:
1. Opened Returns Management Page
2. Clicked "New Return" button

Expected: Create Return page opens
Actual: Nothing happens / Error appears

Screenshot: [attach]
Console: [attach error log]
```

---

## Success Criteria

### Test Passed If:

✅ Completed all 10 basic tests  
✅ No crashes or errors  
✅ All features work as expected  
✅ Data saves correctly  
✅ UI looks professional  
✅ Performance is acceptable

### Ready for Production If:

✅ All tests passed  
✅ No critical bugs found  
✅ User feedback positive  
✅ Documentation complete  
✅ Security verified

---

## Quick Commands

### Run App

```bash
flutter run
```

### Check for Errors

```bash
flutter analyze lib/feature/sales
```

### Hot Reload (while running)

Press `r` in terminal

### Hot Restart (while running)

Press `R` in terminal

---

## Next Steps After Testing

### If Tests Pass ✅

1. Document any minor issues
2. Provide user feedback
3. Approve for production
4. Plan Phase 3B: Discount Engine

### If Tests Fail ❌

1. Document all issues found
2. Prioritize critical vs. minor
3. Report to development team
4. Retest after fixes

---

## Quick Reference

### Navigation Path

```
App → Admin Dashboard → Returns & Refunds
```

### Key Pages

1. **Returns Management** - List all returns
2. **Create Return** - New return workflow
3. **Return Details** - View return info

### Key Actions

- **New Return** - Create new return
- **Approve** - Approve pending return
- **Reject** - Reject pending return
- **View Details** - Open details dialog

### Statuses

- 🟡 **Pending** - Awaiting approval
- 🟢 **Approved** - Manager approved
- 🔴 **Rejected** - Manager rejected
- 🔵 **Completed** - Refund processed

---

**Happy Testing! 🧪**

If you find any issues, refer to:

- `BUG_FIX_SUMMARY.md` - Known fixes
- `PHASE_3A_FULLY_COMPLETE.md` - Feature docs
- `PHASE_3A_COMPLETION_REPORT.md` - Full report

---

_Last Updated: November 3, 2026_  
_Phase 3A: Returns & Refunds - 100% Complete_

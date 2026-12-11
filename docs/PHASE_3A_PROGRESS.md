# 🚧 PHASE 3A: RETURNS & REFUNDS - PROGRESS REPORT

**Status:** 🟡 **IN PROGRESS** (40% Complete)  
**Current Date:** November 2, 2026  
**Estimated Completion:** 60% remaining

---

## ✅ COMPLETED (40%)

### 1. Data Models ✅ (100%)

**File:** `lib/feature/sales/data/models/return_model.dart`

**Components Created:**

- ✅ **ReturnModel** class (full model with 18 fields)
- ✅ **ReturnItemModel** class (individual return items)
- ✅ **ReturnStatus** enum (pending, approved, rejected, completed)
- ✅ **RefundMethod** enum (cash, card, mobileTransfer, storeCredit)
- ✅ **ReturnReason** enum (damaged, expired, wrongItem, customerRequest, qualityIssue, other)
- ✅ **Extensions** for user-friendly labels
- ✅ **fromJson/toJson** methods
- ✅ **copyWith** methods
- ✅ **Equatable** implementation

**Features:**

- Tracks complete return workflow
- Links to invoice and customer
- Multiple items per return
- Batch number tracking
- Restock eligibility flag
- Refund method tracking
- Approval/rejection workflow
- Timestamps for audit trail

---

### 2. Data Source ✅ (100%)

**File:** `lib/feature/sales/data/sources/return_data_source.dart`

**Methods Implemented (11 methods):**

1. ✅ `fetchReturns()` - Get all returns
2. ✅ `fetchReturnsByInvoice()` - Returns for specific invoice
3. ✅ `fetchReturnsByStatus()` - Filter by status
4. ✅ `fetchReturnsByCustomer()` - Customer's returns
5. ✅ `fetchReturnsByDateRange()` - Date range filtering
6. ✅ `addReturn()` - Create new return
7. ✅ `updateReturn()` - Update existing return
8. ✅ `approveReturn()` - Approve and process refund
9. ✅ `rejectReturn()` - Reject with reason
10. ✅ `completeReturn()` - Mark as completed
11. ✅ `deleteReturn()` - Admin delete (testing)
12. ✅ `getReturnStatistics()` - Stats dashboard

**Features:**

- Professional logging with AppLogger
- Comprehensive error handling
- Firestore integration
- Real-time updates
- Order by date (descending)
- Flexible filtering options

---

### 3. State Management ✅ (100%)

#### ReturnState ✅

**File:** `lib/feature/sales/presentation/cubits/return_state.dart`

**State Properties:**

- ✅ returns list
- ✅ filteredReturns list
- ✅ isLoading flag
- ✅ error message
- ✅ selectedFilter
- ✅ searchQuery
- ✅ statistics map

**Computed Properties:**

- ✅ pendingReturns
- ✅ approvedReturns
- ✅ rejectedReturns
- ✅ completedReturns
- ✅ totalReturnAmount
- ✅ pendingCount

#### ReturnCubit ✅

**File:** `lib/feature/sales/presentation/cubits/return_cubit.dart`

**Methods Implemented (11 methods):**

1. ✅ `loadReturns()` - Load all returns
2. ✅ `loadReturnsByInvoice()` - Load by invoice
3. ✅ `loadReturnsByCustomer()` - Load by customer
4. ✅ `addReturn()` - Create new return
5. ✅ `updateReturn()` - Update return
6. ✅ `approveReturn()` - Approve with refund details
7. ✅ `rejectReturn()` - Reject with reason
8. ✅ `completeReturn()` - Mark completed
9. ✅ `deleteReturn()` - Delete return
10. ✅ `filterByStatus()` - Status filtering
11. ✅ `searchReturns()` - Search functionality
12. ✅ `clearError()` - Clear error state

**Features:**

- Proper loading states
- Error handling with messages
- Real-time filtering
- Search by multiple fields
- Statistics tracking
- Professional logging

---

## 🚧 IN PROGRESS / PENDING (60%)

### 4. UI Pages ⏳ (0%)

#### ReturnManagementPage (Not Started)

**Location:** `lib/feature/sales/presentation/pages/return_management_page.dart`

**Features to Implement:**

- [ ] List all returns in cards/table
- [ ] Status badges (color-coded)
- [ ] Search bar
- [ ] Status filter dropdown
- [ ] Date range filter
- [ ] Stats summary cards
- [ ] Click card to view details
- [ ] Approve/Reject buttons
- [ ] Action menu (view, process, delete)
- [ ] Empty state
- [ ] Loading state
- [ ] Error state
- [ ] Responsive design

#### CreateReturnPage (Not Started)

**Location:** `lib/feature/sales/presentation/pages/create_return_page.dart`

**Features to Implement:**

- [ ] Select invoice (search/browse)
- [ ] Display invoice details
- [ ] Select items to return
- [ ] Quantity selector (max = purchased qty)
- [ ] Return reason dropdown per item
- [ ] Restockable checkbox per item
- [ ] Calculate total refund
- [ ] Select refund method
- [ ] Add notes
- [ ] Submit button
- [ ] Validation
- [ ] Toast notifications

#### ReturnDetailsDialog (Not Started)

**Location:** `lib/feature/sales/presentation/widgets/return_details_dialog.dart`

**Features to Implement:**

- [ ] Show complete return details
- [ ] Customer information
- [ ] Items list with reasons
- [ ] Return amount
- [ ] Status timeline
- [ ] Approve/Reject actions
- [ ] Refund method selection
- [ ] Reference number input
- [ ] Notes display/edit
- [ ] Print return slip

---

### 5. Integration ⏳ (0%)

#### Main App (Not Started)

- [ ] Add ReturnCubit to main.dart MultiBlocProvider
- [ ] Initialize ReturnDataSource

#### Admin Sidebar (Not Started)

- [ ] Add "Returns" menu item with icon
- [ ] Position: After "Invoices", before "Users"

#### Admin Dashboard (Not Started)

- [ ] Add route case for 'returns'
- [ ] Route to ReturnManagementPage

#### Invoice Page Enhancement (Not Started)

- [ ] Add "Return Items" button
- [ ] Show return history for invoice
- [ ] Link to return details
- [ ] Indicate if partially/fully returned

---

### 6. Inventory Integration ⏳ (0%)

#### Restock Logic (Not Started)

**When return is approved and items are restockable:**

- [ ] Increase product quantity
- [ ] Update batch quantities
- [ ] Log inventory adjustment
- [ ] Notification to inventory manager

#### Non-Restockable Items (Not Started)

**When items are damaged/expired:**

- [ ] Mark for disposal
- [ ] Update waste tracking
- [ ] Notify quality control

---

### 7. Financial Integration ⏳ (0%)

#### Refund Processing (Not Started)

- [ ] Create refund payment record
- [ ] Update invoice status (partially/fully refunded)
- [ ] Reduce daily sales totals
- [ ] Update financial reports
- [ ] Track refund by method

#### Credit Note Generation (Not Started)

- [ ] Generate credit note if refundMethod = storeCredit
- [ ] Store credit balance for customer
- [ ] Link to customer account
- [ ] Apply to future purchases

---

## 📊 PROGRESS METRICS

| Component             | Status             | Completion |
| --------------------- | ------------------ | ---------- |
| Data Models           | ✅ Complete        | 100%       |
| Data Source           | ✅ Complete        | 100%       |
| State Management      | ✅ Complete        | 100%       |
| UI Pages              | ⏳ Not Started     | 0%         |
| Integration           | ⏳ Not Started     | 0%         |
| Inventory Integration | ⏳ Not Started     | 0%         |
| Financial Integration | ⏳ Not Started     | 0%         |
| **OVERALL**           | 🟡 **In Progress** | **40%**    |

---

## 🎯 NEXT STEPS (Priority Order)

### Step 1: Create ReturnManagementPage (2 hours)

**Priority:** HIGH  
**File:** `lib/feature/sales/presentation/pages/return_management_page.dart`

**What to Build:**

- Grid/list of return cards
- Status badge (pending=orange, approved=green, rejected=red, completed=blue)
- Search by invoice/customer/return ID
- Filter by status dropdown
- Stats cards at top (total, pending, approved, etc.)
- Click card to view details
- Action buttons (approve, reject, complete)

### Step 2: Create CreateReturnPage (2 hours)

**Priority:** HIGH  
**File:** `lib/feature/sales/presentation/pages/create_return_page.dart`

**What to Build:**

- Invoice selection (dropdown or search)
- Display invoice items in list
- Checkboxes to select items to return
- Quantity input (with max validation)
- Return reason dropdown per item
- Restockable toggle per item
- Total refund amount calculation
- Refund method selection
- Notes textarea
- Submit button with validation

### Step 3: Create ReturnDetailsDialog (1 hour)

**Priority:** MEDIUM  
**File:** `lib/feature/sales/presentation/widgets/return_details_dialog.dart`

**What to Build:**

- Modal dialog showing full return details
- Customer info section
- Items table with reasons
- Status timeline
- Action buttons (approve/reject if pending)
- Refund method and reference
- Notes section
- Print button (future)

### Step 4: Integration (1 hour)

**Priority:** HIGH

**Tasks:**

- Add ReturnCubit to main.dart
- Add "Returns" to admin sidebar
- Add route to admin dashboard
- Test navigation

### Step 5: Invoice Enhancement (1 hour)

**Priority:** MEDIUM

**Tasks:**

- Add "Return Items" button to invoice detail page
- Show return history
- Indicate return status on invoice list

### Step 6: Testing (1 hour)

**Priority:** HIGH

**Test Scenarios:**

- Create return from invoice
- Approve return with cash refund
- Reject return with reason
- Filter by status
- Search returns
- Verify stats update

---

## 📦 FIRESTORE COLLECTION

### `/returns` Collection Structure

```json
{
  "id": "return-uuid",
  "invoiceId": "invoice-uuid",
  "customerId": "customer-uuid",
  "customerName": "John Doe",
  "customerEmail": "john@example.com",
  "items": [
    {
      "productBarcode": "123456",
      "productName": "Amoxicillin 500mg",
      "quantity": 2,
      "unitPrice": 5.5,
      "totalPrice": 11.0,
      "batchNumber": "BATCH-001",
      "returnReason": "expired",
      "returnReasonDetail": "Product expired 2 months ago",
      "isRestockable": false
    }
  ],
  "totalAmount": 11.0,
  "reason": "Customer found expired product",
  "status": "pending",
  "requestedBy": "user-uuid",
  "processedBy": null,
  "returnDate": "2026-11-02T10:00:00.000Z",
  "processedDate": null,
  "refundMethod": "cash",
  "refundReference": null,
  "notes": null,
  "createdAt": "2026-11-02T10:00:00.000Z",
  "updatedAt": "2026-11-02T10:00:00.000Z"
}
```

---

## 🔒 SECURITY RULES (Recommended)

```javascript
// Returns collection
match /returns/{returnId} {
  allow read: if isEmployee();
  allow create: if isEmployee();
  allow update: if isAdmin() ||
    (isEmployee() && resource.data.status == 'pending');
  allow delete: if isAdmin();
}
```

---

## 💡 BUSINESS LOGIC NOTES

### Return Workflow:

1. **Employee creates return** → Status: pending
2. **Admin reviews** → Approves or Rejects
3. **If approved** → Refund issued → Status: completed
4. **If rejected** → Reason provided → Status: rejected

### Refund Methods:

- **Cash:** Immediate cash refund at POS
- **Card:** Refund to original card
- **Mobile Transfer:** Mobile money refund
- **Store Credit:** Credit note for future purchase

### Inventory Impact:

- **Restockable items:** Add back to inventory
- **Non-restockable:** Mark for disposal/write-off

---

## 🎯 ESTIMATED REMAINING TIME

| Task                 | Time        |
| -------------------- | ----------- |
| ReturnManagementPage | 2 hours     |
| CreateReturnPage     | 2 hours     |
| ReturnDetailsDialog  | 1 hour      |
| Integration          | 1 hour      |
| Invoice Enhancement  | 1 hour      |
| Testing              | 1 hour      |
| **TOTAL**            | **8 hours** |

---

## 🚀 READY TO CONTINUE

**Current Status:** Backend complete, UI pending

**Next Action:** Create ReturnManagementPage

**Would you like me to:**

1. ✅ Continue with UI (ReturnManagementPage)
2. ⏸️ Take a break and review progress
3. 🔄 Test backend first (create test data)

**What's your choice?**

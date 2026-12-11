# 📋 PHASE 3: SALES & FINANCIAL MANAGEMENT

**Status:** 🚧 In Progress  
**Start Date:** November 2, 2026  
**Estimated Duration:** 2-3 days  
**Complexity:** High (financial calculations, compliance)

---

## 🎯 PHASE 3 OBJECTIVES

Transform the basic POS into an enterprise-grade financial management system with:

1. Returns and refunds system
2. Advanced discount engine
3. Tax calculation system
4. Split payment support
5. Expense tracking
6. Payment reconciliation
7. Credit/debit notes
8. Financial reports

---

## 📊 CURRENT STATE ANALYSIS

### Existing Features (From Phase 1 & 2):

- ✅ Basic sales (InvoiceModel has fields but not implemented)
- ✅ Simple invoicing
- ✅ Product inventory
- ✅ User management
- ✅ Batch tracking

### What's Missing (Phase 3 Targets):

- ❌ Returns/refunds
- ❌ Advanced discounts (currently basic)
- ❌ Tax calculations (fields exist but not computed)
- ❌ Split payments (single payment only)
- ❌ Expense tracking
- ❌ Payment reconciliation
- ❌ Financial reports

---

## 🗂️ PHASE 3 ARCHITECTURE

### New Models (7 models)

#### 1. ReturnModel

```dart
class ReturnModel {
  String id;
  String invoiceId;
  String customerId;
  List<ReturnItemModel> items;
  double totalAmount;
  String reason;
  ReturnStatus status; // pending, approved, rejected, completed
  String processedBy;
  DateTime returnDate;
  DateTime? processedDate;
  RefundMethod refundMethod; // cash, card, store_credit
  String? refundReference;
  String? notes;
  DateTime createdAt;
}
```

#### 2. ReturnItemModel

```dart
class ReturnItemModel {
  String productBarcode;
  String productName;
  int quantity;
  double unitPrice;
  double totalPrice;
  String? batchNumber;
  String returnReason; // damaged, expired, wrong_item, customer_request
  bool isRestockable;
}
```

#### 3. DiscountModel

```dart
class DiscountModel {
  String id;
  String code;
  String name;
  DiscountType type; // percentage, fixed_amount, buy_x_get_y
  double value;
  double? minPurchaseAmount;
  int? minQuantity;
  List<String>? applicableProducts;
  List<String>? applicableCategories;
  DateTime startDate;
  DateTime endDate;
  int? usageLimit;
  int usageCount;
  bool isActive;
  String? description;
}
```

#### 4. TaxConfigModel

```dart
class TaxConfigModel {
  String id;
  String name;
  double rate; // percentage
  TaxType type; // vat, sales_tax, service_tax
  bool isInclusive; // price includes tax or added on top
  List<String>? exemptProducts;
  List<String>? exemptCategories;
  bool isActive;
  DateTime effectiveFrom;
}
```

#### 5. PaymentModel

```dart
class PaymentModel {
  String id;
  String invoiceId;
  String? returnId;
  PaymentType type; // cash, card, mobile_money, bank_transfer
  double amount;
  String? reference;
  String? cardLastFour;
  String? mobileNumber;
  PaymentStatus status; // pending, completed, failed, refunded
  DateTime paymentDate;
  String processedBy;
}
```

#### 6. ExpenseModel

```dart
class ExpenseModel {
  String id;
  String category; // rent, utilities, salaries, supplies, other
  String description;
  double amount;
  DateTime expenseDate;
  String? supplierId;
  String? receipt;
  String recordedBy;
  ExpenseStatus status; // pending, approved, paid
  String? approvedBy;
  DateTime? approvedDate;
  String? notes;
  DateTime createdAt;
}
```

#### 7. CreditNoteModel

```dart
class CreditNoteModel {
  String id;
  String customerId;
  String? returnId;
  double amount;
  double balanceRemaining;
  DateTime issueDate;
  DateTime expiryDate;
  String issuedBy;
  bool isActive;
  String? notes;
  DateTime createdAt;
}
```

### New Data Sources (7 sources)

1. **ReturnDataSource**
   - fetchReturns()
   - fetchReturnsByInvoice()
   - fetchReturnsByStatus()
   - addReturn()
   - updateReturn()
   - processReturn()
   - approveReturn()
   - rejectReturn()

2. **DiscountDataSource**
   - fetchDiscounts()
   - fetchActiveDiscounts()
   - validateDiscount()
   - calculateDiscount()
   - addDiscount()
   - updateDiscount()
   - deactivateDiscount()

3. **TaxConfigDataSource**
   - fetchTaxConfigs()
   - fetchActiveTaxConfig()
   - calculateTax()
   - addTaxConfig()
   - updateTaxConfig()

4. **PaymentDataSource**
   - fetchPayments()
   - fetchPaymentsByInvoice()
   - fetchPaymentsByDateRange()
   - addPayment()
   - updatePayment()
   - reconcilePayments()

5. **ExpenseDataSource**
   - fetchExpenses()
   - fetchExpensesByCategory()
   - fetchExpensesByDateRange()
   - addExpense()
   - updateExpense()
   - approveExpense()

6. **CreditNoteDataSource**
   - fetchCreditNotes()
   - fetchCreditNotesByCustomer()
   - addCreditNote()
   - applyCreditNote()
   - deactivateCreditNote()

7. **FinancialReportDataSource**
   - generateSalesReport()
   - generateExpenseReport()
   - generateProfitLossReport()
   - generateTaxReport()
   - generateCashFlowReport()

### New Cubits (7 cubits + states)

1. **ReturnCubit** - Manage returns/refunds
2. **DiscountCubit** - Discount management
3. **TaxCubit** - Tax configuration
4. **PaymentCubit** - Payment processing
5. **ExpenseCubit** - Expense tracking
6. **CreditNoteCubit** - Store credit management
7. **FinancialReportCubit** - Reports generation

### New UI Pages (10 pages)

1. **ReturnManagementPage** - List and manage returns
2. **CreateReturnPage** - Process new return
3. **DiscountManagementPage** - Manage discounts
4. **DiscountFormDialog** - Add/edit discount
5. **TaxConfigurationPage** - Tax settings
6. **PaymentHistoryPage** - Payment records
7. **ExpenseManagementPage** - Track expenses
8. **ExpenseFormDialog** - Add/edit expense
9. **CreditNoteManagementPage** - Store credit
10. **FinancialReportsPage** - Comprehensive reports

### Enhanced Existing Features

1. **Sales POS Page**
   - Add discount selection dropdown
   - Show tax breakdown
   - Split payment support
   - Apply credit notes
   - Quick return button

2. **Invoice Page**
   - Show tax details
   - Show discount details
   - Show payment method breakdown
   - Add return button
   - Generate credit note

3. **Enhanced InvoiceModel**
   - Already has fields from Phase 1
   - Add payment tracking
   - Add return status

---

## 🎯 IMPLEMENTATION PHASES

### Phase 3A: Returns & Refunds (Day 1) 🎯 **STARTING HERE**

**Priority:** HIGH  
**Estimated Time:** 6-8 hours

**Deliverables:**

1. ✅ ReturnModel + ReturnItemModel
2. ✅ ReturnDataSource (8 methods)
3. ✅ ReturnCubit + ReturnState
4. ✅ ReturnManagementPage (list, filter, approve/reject)
5. ✅ CreateReturnPage (select invoice, items, reason)
6. ✅ Return button on invoices
7. ✅ Refund processing (cash/card/credit note)

**Business Value:**

- Handle customer returns professionally
- Maintain customer satisfaction
- Track return reasons for insights
- Restock inventory when appropriate
- Issue refunds or store credit

---

### Phase 3B: Discount Engine (Day 1-2)

**Priority:** HIGH  
**Estimated Time:** 4-6 hours

**Deliverables:**

1. ✅ DiscountModel
2. ✅ DiscountDataSource (7 methods)
3. ✅ DiscountCubit + DiscountState
4. ✅ DiscountManagementPage
5. ✅ DiscountFormDialog
6. ✅ Discount code validation
7. ✅ Discount calculation engine
8. ✅ POS integration (apply discount)

**Business Value:**

- Flexible promotional campaigns
- Loyalty rewards
- Bulk purchase discounts
- Time-bound offers
- Category/product-specific discounts

---

### Phase 3C: Tax System (Day 2)

**Priority:** MEDIUM  
**Estimated Time:** 3-4 hours

**Deliverables:**

1. ✅ TaxConfigModel
2. ✅ TaxConfigDataSource (5 methods)
3. ✅ TaxCubit + TaxState
4. ✅ TaxConfigurationPage
5. ✅ Tax calculation engine (inclusive/exclusive)
6. ✅ POS integration (show tax breakdown)
7. ✅ Invoice tax details

**Business Value:**

- Regulatory compliance (VAT/GST)
- Accurate tax calculations
- Tax exemptions support
- Audit trail
- Tax reports

---

### Phase 3D: Split Payments (Day 2)

**Priority:** HIGH  
**Estimated Time:** 3-4 hours

**Deliverables:**

1. ✅ PaymentModel
2. ✅ PaymentDataSource (6 methods)
3. ✅ PaymentCubit + PaymentState
4. ✅ Split payment dialog
5. ✅ Multiple payment methods per invoice
6. ✅ Payment history page
7. ✅ Payment reconciliation

**Business Value:**

- Accept multiple payment methods
- Customer convenience
- Reduce cash handling
- Better cash flow tracking
- Reconciliation support

---

### Phase 3E: Expense Tracking (Day 2-3)

**Priority:** MEDIUM  
**Estimated Time:** 3-4 hours

**Deliverables:**

1. ✅ ExpenseModel
2. ✅ ExpenseDataSource (6 methods)
3. ✅ ExpenseCubit + ExpenseState
4. ✅ ExpenseManagementPage
5. ✅ ExpenseFormDialog
6. ✅ Expense categories
7. ✅ Approval workflow

**Business Value:**

- Track all business expenses
- Category-wise expense analysis
- Approval workflow
- Profit calculation
- Budget management

---

### Phase 3F: Credit Notes (Day 3)

**Priority:** LOW  
**Estimated Time:** 2-3 hours

**Deliverables:**

1. ✅ CreditNoteModel
2. ✅ CreditNoteDataSource (5 methods)
3. ✅ CreditNoteCubit + CreditNoteState
4. ✅ CreditNoteManagementPage
5. ✅ Apply credit note in POS
6. ✅ Credit note expiry

**Business Value:**

- Alternative to cash refunds
- Customer retention
- Reduce cash outflow
- Track store credit usage

---

### Phase 3G: Financial Reports (Day 3)

**Priority:** HIGH  
**Estimated Time:** 4-5 hours

**Deliverables:**

1. ✅ FinancialReportDataSource (5 methods)
2. ✅ FinancialReportCubit + FinancialReportState
3. ✅ FinancialReportsPage
4. ✅ Sales report (daily/weekly/monthly)
5. ✅ Expense report
6. ✅ Profit & Loss statement
7. ✅ Tax summary report
8. ✅ Cash flow report
9. ✅ Export to PDF/Excel

**Business Value:**

- Business performance visibility
- Data-driven decisions
- Financial planning
- Tax preparation
- Investor reporting

---

## 🔥 QUICK WINS (Implement First)

1. **Returns System** (Day 1 Morning) ⭐⭐⭐
   - Immediate business need
   - Customer satisfaction
   - Inventory management

2. **Discount Engine** (Day 1 Afternoon) ⭐⭐⭐
   - Marketing campaigns
   - Competitive advantage
   - Customer acquisition

3. **Split Payments** (Day 2 Morning) ⭐⭐⭐
   - Customer convenience
   - Increase sales
   - Cash flow

4. **Financial Reports** (Day 2-3) ⭐⭐⭐
   - Business insights
   - Decision-making
   - Compliance

---

## 📦 FIRESTORE COLLECTIONS (7 new)

1. `/returns` - Return records
2. `/discounts` - Discount configurations
3. `/tax_configs` - Tax settings
4. `/payments` - Payment records (currently embedded in invoices)
5. `/expenses` - Business expenses
6. `/credit_notes` - Store credit
7. `/financial_reports` - Generated reports (cached)

---

## 🔐 SECURITY CONSIDERATIONS

### Firestore Rules:

```javascript
// Returns (admin/employee)
match /returns/{returnId} {
  allow read: if isEmployee();
  allow create: if isEmployee();
  allow update: if isAdmin(); // Approval requires admin
}

// Discounts (admin only)
match /discounts/{discountId} {
  allow read: if isEmployee();
  allow write: if isAdmin();
}

// Tax configs (admin only)
match /tax_configs/{taxId} {
  allow read: if isEmployee();
  allow write: if isAdmin();
}

// Payments (admin/employee read, admin write)
match /payments/{paymentId} {
  allow read: if isEmployee();
  allow write: if isAdmin();
}

// Expenses (admin/employee create, admin approve)
match /expenses/{expenseId} {
  allow read: if isEmployee();
  allow create: if isEmployee();
  allow update: if isAdmin(); // Approval
}

// Credit notes (admin only)
match /credit_notes/{creditId} {
  allow read: if isEmployee();
  allow write: if isAdmin();
}

// Financial reports (admin only)
match /financial_reports/{reportId} {
  allow read: if isAdmin();
  allow write: if isAdmin();
}
```

---

## 🎯 SUCCESS METRICS

### Phase 3A (Returns):

- [ ] Can create return from invoice
- [ ] Can select return items and quantities
- [ ] Can specify return reason
- [ ] Can approve/reject returns
- [ ] Can issue cash refund
- [ ] Can issue credit note
- [ ] Inventory updates on return

### Phase 3B (Discounts):

- [ ] Can create percentage discount
- [ ] Can create fixed amount discount
- [ ] Can set date range
- [ ] Can apply to categories/products
- [ ] Discount validates at POS
- [ ] Usage limit enforced
- [ ] Discount shows on invoice

### Phase 3C (Tax):

- [ ] Can configure tax rate
- [ ] Tax calculates correctly (inclusive/exclusive)
- [ ] Tax shows on invoice
- [ ] Tax exemptions work
- [ ] Tax report generates

### Phase 3D (Split Payments):

- [ ] Can split payment across methods
- [ ] Can pay partial amounts
- [ ] Payment methods tracked
- [ ] Payment history accessible
- [ ] Reconciliation works

### Phase 3E (Expenses):

- [ ] Can add expenses with category
- [ ] Can attach receipt
- [ ] Approval workflow works
- [ ] Expense reports generate
- [ ] P&L includes expenses

### Phase 3F (Credit Notes):

- [ ] Credit note generated from return
- [ ] Credit note applies at POS
- [ ] Balance tracks correctly
- [ ] Expiry enforced
- [ ] Customer can view balance

### Phase 3G (Reports):

- [ ] Sales report shows revenue
- [ ] Expense report shows costs
- [ ] P&L shows profit
- [ ] Tax report accurate
- [ ] Can export to PDF

---

## 🚀 PHASE 3A: RETURNS & REFUNDS - LET'S START!

**First Implementation:** Returns System  
**Reason:** Highest business priority, customer satisfaction

### Step 1: Create Models

1. ReturnModel
2. ReturnItemModel

### Step 2: Create Data Source

1. ReturnDataSource with 8 methods

### Step 3: Create State Management

1. ReturnCubit
2. ReturnState

### Step 4: Create UI

1. ReturnManagementPage
2. CreateReturnPage
3. Integration with Invoice page

### Step 5: Integration

1. Add to main.dart
2. Add to admin sidebar
3. Test end-to-end

---

**Ready to start Phase 3A: Returns & Refunds?**

This is the foundation for advanced financial management. Once returns are working, we'll add discounts, then taxes, then split payments, and finally comprehensive reports.

**Estimated Time for Phase 3A:** 6-8 hours  
**Let's begin! 🚀**

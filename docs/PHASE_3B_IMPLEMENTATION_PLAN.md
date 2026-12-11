# Phase 3B: Discount Engine - Implementation Plan

**Start Date:** November 3, 2026  
**Target:** Complete discount system for POS  
**Estimated Duration:** 2-3 days

---

## Overview

Build a comprehensive discount engine that supports multiple discount types, promotional campaigns, usage limits, and seamless POS integration.

---

## Features to Implement

### 1. Discount Types

- **Percentage Discount** (e.g., 10% off)
- **Fixed Amount Discount** (e.g., ETB 5 off)
- **Buy One Get One (BOGO)**
- **Buy X Get Y** (e.g., Buy 2 Get 1 Free)
- **Bundle Discount** (e.g., 3 items for ETB 20)

### 2. Discount Scope

- **Product-specific** - Apply to specific products
- **Category-specific** - Apply to product categories
- **Cart-level** - Apply to entire purchase
- **Customer-specific** - Loyalty/VIP discounts

### 3. Discount Rules

- **Minimum purchase amount**
- **Minimum quantity**
- **Maximum discount amount** (cap)
- **Usage limits** (per customer, total uses)
- **Time restrictions** (valid from/to)
- **Day/time restrictions** (weekend only, happy hour)

### 4. Promotional Campaigns

- **Name and description**
- **Active/Inactive status**
- **Priority** (when multiple discounts apply)
- **Auto-apply vs. coupon code**
- **Stackable/Non-stackable**

---

## Implementation Phases

### Phase 3B.1: Backend - Discount Models (60 min)

**Files to Create:**

- `lib/feature/discounts/data/models/discount_model.dart`
- `lib/feature/discounts/data/models/discount_rule_model.dart`
- `lib/feature/discounts/data/models/campaign_model.dart`

**What to Build:**

- DiscountModel with all fields
- DiscountType enum
- DiscountScope enum
- ApplicableTo enum
- Discount calculation logic
- Validation methods

---

### Phase 3B.2: Backend - Data Layer (45 min)

**Files to Create:**

- `lib/feature/discounts/data/sources/discount_data_source.dart`

**Methods to Implement:**

```dart
- fetchDiscounts()
- fetchActiveDiscounts()
- fetchDiscountsByType()
- fetchDiscountsByScope()
- addDiscount()
- updateDiscount()
- deleteDiscount()
- activateDiscount()
- deactivateDiscount()
- validateDiscountCode()
- recordDiscountUsage()
- getDiscountStatistics()
```

---

### Phase 3B.3: Backend - State Management (45 min)

**Files to Create:**

- `lib/feature/discounts/presentation/cubits/discount_cubit.dart`
- `lib/feature/discounts/presentation/cubits/discount_state.dart`

**State Features:**

- Load discounts
- Filter by type/scope/status
- Search discounts
- Activate/deactivate
- Track loading/error states

---

### Phase 3B.4: UI - Discount Management Page (90 min)

**Files to Create:**

- `lib/feature/discounts/presentation/pages/discount_management_page.dart`

**Features:**

- List all discounts
- Filter by type, scope, status
- Search by name/code
- Statistics cards
- Create/Edit/Delete actions
- Activate/Deactivate toggle
- Professional styling

---

### Phase 3B.5: UI - Create/Edit Discount Page (120 min)

**Files to Create:**

- `lib/feature/discounts/presentation/pages/create_discount_page.dart`
- `lib/feature/discounts/presentation/widgets/discount_form_widgets.dart`

**Form Steps:**

1. **Basic Info** - Name, description, type
2. **Discount Value** - Amount/percentage
3. **Scope & Products** - What products/categories
4. **Rules & Limits** - Min purchase, usage limits
5. **Schedule** - Valid from/to, time restrictions
6. **Preview** - Show how discount works

---

### Phase 3B.6: POS Integration - Discount Application (90 min)

**Files to Modify:**

- `lib/feature/pos/presentation/cubits/pos_cubit.dart`
- `lib/feature/pos/presentation/pages/pos_page.dart`

**Features to Add:**

- Apply discount button
- Discount selection dialog
- Coupon code input
- Auto-apply eligible discounts
- Show discount in cart
- Update total with discount
- Discount line item in invoice

---

### Phase 3B.7: UI - Discount Widgets (60 min)

**Files to Create:**

- `lib/feature/discounts/presentation/widgets/discount_card_widget.dart`
- `lib/feature/discounts/presentation/widgets/discount_details_dialog.dart`
- `lib/feature/discounts/presentation/widgets/apply_discount_dialog.dart`

---

### Phase 3B.8: Analytics & Reporting (45 min)

**Files to Create:**

- `lib/feature/discounts/presentation/widgets/discount_analytics_widget.dart`

**Metrics:**

- Total discounts given
- Most used discounts
- Revenue impact
- Usage by type
- Active vs inactive
- Upcoming expiries

---

### Phase 3B.9: Integration & Testing (45 min)

**Tasks:**

- Add DiscountCubit to main.dart
- Add menu item in admin sidebar
- Add routing
- Test all workflows
- Fix bugs
- Documentation

---

## Database Schema

### Collection: `discounts`

```javascript
{
  id: string (UUID)
  name: string
  description: string
  code: string? (coupon code)
  type: string (percentage|fixed|bogo|buyXgetY|bundle)
  scope: string (product|category|cart|customer)
  value: number (percentage or amount)

  // Applicable items
  applicableProducts: [string] (product barcodes)
  applicableCategories: [string] (category IDs)
  applicableCustomers: [string] (customer IDs)

  // Rules
  minPurchaseAmount: number?
  minQuantity: number?
  maxDiscountAmount: number?
  maxUsesPerCustomer: number?
  maxTotalUses: number?
  currentUses: number (default 0)

  // Schedule
  validFrom: timestamp
  validTo: timestamp
  daysOfWeek: [number]? (0-6, Sun-Sat)
  hoursOfDay: {start: number, end: number}?

  // Settings
  isActive: boolean
  autoApply: boolean
  isStackable: boolean
  priority: number

  // BOGO specific
  buyQuantity: number?
  getQuantity: number?

  // Metadata
  createdBy: string (user ID)
  createdAt: timestamp
  updatedAt: timestamp
  lastUsedAt: timestamp?
}
```

### Collection: `discount_usage`

```javascript
{
  id: string;
  discountId: string;
  invoiceId: string;
  customerId: string;
  discountAmount: number;
  appliedAt: timestamp;
}
```

---

## Discount Calculation Logic

### Percentage Discount

```dart
discountAmount = (subtotal * percentage) / 100
if (maxDiscountAmount != null) {
  discountAmount = min(discountAmount, maxDiscountAmount)
}
```

### Fixed Amount

```dart
discountAmount = fixedAmount
// Applied once per invoice
```

### BOGO (Buy One Get One)

```dart
// Buy X Get Y Free
paidItems = quantity
freeItems = (quantity ~/ (buyQuantity + getQuantity)) * getQuantity
discountAmount = freeItems * unitPrice
```

### Bundle

```dart
// 3 items for ETB 20
bundleCount = quantity ~/ bundleSize
normalPrice = bundleCount * bundleSize * unitPrice
bundlePrice = bundleCount * bundlePriceTotal
discountAmount = normalPrice - bundlePrice
```

---

## User Workflows

### Workflow 1: Create Percentage Discount

```
1. Admin → Discounts
2. Click "New Discount"
3. Enter name: "Summer Sale"
4. Select type: Percentage
5. Enter value: 15%
6. Select scope: Category
7. Choose category: Medicine
8. Set min purchase: ETB 50
9. Set valid dates
10. Set max uses: 100
11. Click "Create"
12. Discount created ✅
```

### Workflow 2: Apply Discount in POS

```
1. Cashier adds items to cart
2. Subtotal shows: ETB 75
3. Click "Apply Discount"
4. Select "Summer Sale" (15% off)
5. Discount applied: -ETB 11.25
6. New total: ETB 63.75
7. Complete sale
8. Invoice shows discount line item
```

### Workflow 3: Use Coupon Code

```
1. Customer provides code: "SAVE20"
2. Cashier clicks "Coupon Code"
3. Enters: SAVE20
4. System validates code
5. Discount applied automatically
6. Shows: "20% off - Coupon SAVE20"
```

---

## UI Mockups

### Discount Management Page

```
┌─────────────────────────────────────────────┐
│ Discounts Management                        │
├─────────────────────────────────────────────┤
│ [Search...] [Type▼] [Status▼] [+New]      │
├─────────────────────────────────────────────┤
│ Statistics                                  │
│ ┌────────┐ ┌────────┐ ┌────────┐          │
│ │ Total  │ │ Active │ │ Used   │          │
│ │   12   │ │    8   │ │  256   │          │
│ └────────┘ └────────┘ └────────┘          │
├─────────────────────────────────────────────┤
│ ┌─────────────────────────────────────────┐ │
│ │ 🏷️ Summer Sale (15% OFF)              │ │
│ │ Category: Medicine | Min: ETB 50       │ │
│ │ Valid: Nov 1-30 | Used: 45/100         │ │
│ │ [●Active]      [Edit] [Deactivate]     │ │
│ └─────────────────────────────────────────┘ │
│ ┌─────────────────────────────────────────┐ │
│ │ 🏷️ BOGO Special (Buy 2 Get 1 Free)    │ │
│ │ Products: Vitamins | No min purchase   │ │
│ │ Valid: Nov 1-7 | Used: 23/50           │ │
│ │ [●Active]      [Edit] [Deactivate]     │ │
│ └─────────────────────────────────────────┘ │
└─────────────────────────────────────────────┘
```

### Apply Discount in POS

```
┌─────────────────────────────────────────────┐
│ Apply Discount                              │
├─────────────────────────────────────────────┤
│ Current Total: ETB 75.00                    │
│                                             │
│ Available Discounts:                        │
│ ○ Summer Sale (15% off)                     │
│   Save: ETB 11.25 → Total: ETB 63.75       │
│                                             │
│ ○ Senior Citizen (10% off)                  │
│   Save: ETB 7.50 → Total: ETB 67.50        │
│                                             │
│ ─────────────────────────────────────────   │
│                                             │
│ Or enter coupon code:                       │
│ [________________]  [Apply]                 │
│                                             │
│ [Cancel]                    [Apply Selected]│
└─────────────────────────────────────────────┘
```

---

## Success Criteria

### Phase 3B Complete When:

- [ ] All discount types implemented
- [ ] CRUD operations working
- [ ] POS integration complete
- [ ] Discounts apply correctly
- [ ] Usage tracking working
- [ ] Analytics dashboard
- [ ] Zero compilation errors
- [ ] All workflows tested

---

## Estimated Time Breakdown

| Task                  | Time         | Priority |
| --------------------- | ------------ | -------- |
| Discount Models       | 60 min       | High     |
| Data Source           | 45 min       | High     |
| State Management      | 45 min       | High     |
| Management Page       | 90 min       | High     |
| Create/Edit Page      | 120 min      | High     |
| POS Integration       | 90 min       | Critical |
| Discount Widgets      | 60 min       | Medium   |
| Analytics             | 45 min       | Medium   |
| Integration & Testing | 45 min       | High     |
| **TOTAL**             | **10 hours** |          |

---

## Dependencies

### Required:

- ✅ Phase 3A complete (for reference)
- ✅ POS system working
- ✅ Product/Category system
- ✅ Invoice system

### Nice to Have:

- Customer management system (for customer-specific discounts)
- Loyalty program integration

---

## Risk Assessment

### Low Risk:

- Basic discount models
- Data layer
- UI pages

### Medium Risk:

- Discount calculation logic (needs thorough testing)
- POS integration (don't break existing functionality)

### Mitigation:

- Extensive testing of calculations
- Backward compatibility checks
- Step-by-step integration

---

## Next Steps

### Start with Phase 3B.1: Discount Models

I'll create:

1. DiscountModel with all fields
2. Enums for types and scopes
3. Calculation logic
4. Validation methods

Ready to start? 🚀

# FlavorFlex - Dynamic Taste Profile System

## Overview

FlavorFlex is a comprehensive culinary management smart contract built on the Stacks blockchain. It enables dynamic switching between different taste profiles while maintaining detailed logs of all cooking sessions, chef statistics, and user preferences.

## Core Concept

The contract manages multiple "taste profiles" - distinct culinary approaches that apply different mathematical formulas to ingredient combinations. Each profile represents a unique cooking philosophy, from gentle balanced flavors to intense explosive combinations.

## Features

###  Multiple Taste Profiles
- Switch between pre-defined and custom taste profiles
- Each profile has unique characteristics and calculations
- Track usage statistics and ratings for each profile

###  Chef Management
- Designated chef controls system operations
- Transfer chef role to new addresses
- Chef reputation and performance tracking

###  Comprehensive Statistics
- Individual chef performance metrics
- Best scores and average quality tracking
- Revenue generation monitoring
- Session-by-session detailed logs

###  User Favorites
- Users can save their preferred taste profiles
- Up to 10 favorites per user
- Quick access to favorite cooking styles

###  Safety Features
- Emergency halt/resume functionality
- Input validation on all operations
- Authorization checks for admin functions

## Taste Profiles

### 1. Mild-Zen (ID: 1)
**Philosophy**: Gentle balanced flavors with subtle aromatics
- **Formula**: x + y
- **Rating**: 85/100
- **Best For**: Everyday cooking, health-conscious meals
- **Character**: Simple, clean, harmonious

### 2. Bold-Fire (ID: 2)
**Philosophy**: Intense explosive taste with powerful spices
- **Formula**: x × y²
- **Rating**: 92/100
- **Best For**: Special occasions, flavor enthusiasts
- **Character**: Dramatic, memorable, intense

### 3. Wild-Fusion (ID: 3)
**Philosophy**: Unexpected flavor combinations
- **Formula**: 2x + y/2
- **Rating**: 78/100
- **Best For**: Experimental cooking, creative dishes
- **Character**: Surprising, innovative, bold

## Smart Contract Functions

### Read-Only Functions

#### `get-active()`
Returns the currently active taste profile ID.
```clarity
(contract-call? .flavor-flex get-active)
;; Returns: (ok uint)
```

#### `get-taste(uint)`
Retrieves complete information about a specific taste profile.
```clarity
(contract-call? .flavor-flex get-taste u1)
;; Returns: (optional { tag, notes, live, added, uses, rating })
```

#### `list-tastes()`
Returns a list of all available taste profiles.
```clarity
(contract-call? .flavor-flex list-tastes)
;; Returns: (list of taste profiles)
```

#### `get-cook(uint)`
Fetches details of a specific cooking session.
```clarity
(contract-call? .flavor-flex get-cook u1)
;; Returns: (optional { taste-id, cooker, when, score, ingredient-a, ingredient-b, quality })
```

#### `total-cooks()`
Returns the total number of cooking sessions.
```clarity
(contract-call? .flavor-flex total-cooks)
;; Returns: uint
```

#### `who-chef()`
Returns the current chef's principal address.
```clarity
(contract-call? .flavor-flex who-chef)
;; Returns: principal
```

#### `is-halted()`
Checks if the system is currently halted.
```clarity
(contract-call? .flavor-flex is-halted)
;; Returns: bool
```

#### `get-taste-count()`
Returns total number of taste profiles created.
```clarity
(contract-call? .flavor-flex get-taste-count)
;; Returns: uint
```

#### `get-revenue()`
Returns total revenue generated from all sessions.
```clarity
(contract-call? .flavor-flex get-revenue)
;; Returns: uint
```

#### `get-reputation()`
Returns the chef's current reputation score.
```clarity
(contract-call? .flavor-flex get-reputation)
;; Returns: uint
```

#### `get-chef-stats(principal)`
Returns performance statistics for a specific chef.
```clarity
(contract-call? .flavor-flex get-chef-stats 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
;; Returns: (optional { total-cooks, best-score, avg-quality, last-cook })
```

#### `get-favorites(principal)`
Returns a user's favorite taste profiles.
```clarity
(contract-call? .flavor-flex get-favorites 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
;; Returns: (list of taste IDs)
```

### State-Changing Functions (Chef Only)

#### `flip(uint)`
Switch to a different taste profile.
```clarity
(contract-call? .flavor-flex flip u2)
;; Returns: (ok uint) or error
;; Errors: ERR-NO-AUTH, ERR-HALTED, ERR-NOT-FOUND, ERR-SAME-ONE
```

#### `add-taste(uint, string-ascii, string-ascii)`
Create a new taste profile.
```clarity
(contract-call? .flavor-flex add-taste u4 "smoky-bbq" "Rich charcoal flavors with sweet undertones")
;; Returns: (ok uint) or error
;; Errors: ERR-NO-AUTH, ERR-EMPTY-NAME, ERR-ID-EXISTS
```

#### `rate-taste(uint, uint)`
Update the rating of a taste profile (0-100).
```clarity
(contract-call? .flavor-flex rate-taste u1 u95)
;; Returns: (ok bool) or error
;; Errors: ERR-NO-AUTH, ERR-NOT-FOUND, ERR-INVALID-AMOUNT
```

#### `hand-off(principal)`
Transfer chef role to a new address.
```clarity
(contract-call? .flavor-flex hand-off 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
;; Returns: (ok principal) or error
;; Errors: ERR-NO-AUTH
```

#### `halt()`
Emergency halt all system operations.
```clarity
(contract-call? .flavor-flex halt)
;; Returns: (ok bool) or error
;; Errors: ERR-NO-AUTH
```

#### `go()`
Resume system operations after halt.
```clarity
(contract-call? .flavor-flex go)
;; Returns: (ok bool) or error
;; Errors: ERR-NO-AUTH
```

### State-Changing Functions (Anyone)

#### `cook(uint, uint)`
Create a dish using the current taste profile.
```clarity
(contract-call? .flavor-flex cook u25 u15)
;; Returns: (ok uint) - the calculated score
;; Errors: ERR-HALTED, ERR-INVALID-AMOUNT
```

#### `add-favorite(uint)`
Add a taste profile to your favorites list.
```clarity
(contract-call? .flavor-flex add-favorite u2)
;; Returns: (ok bool) or error
;; Errors: ERR-NOT-FOUND, ERR-INVALID-AMOUNT
```

## Usage Examples

### Basic Cooking Session
```clarity
;; 1. Check which taste is active
(contract-call? .flavor-flex get-active)
;; Returns: u1 (mild-zen)

;; 2. Cook with ingredients
(contract-call? .flavor-flex cook u30 u20)
;; Returns: (ok u50) - mild-zen uses addition

;; 3. View your cooking session
(contract-call? .flavor-flex get-cook u1)
```

### Switching Taste Profiles
```clarity
;; Chef switches to bold-fire for special event
(contract-call? .flavor-flex flip u2)

;; Now cooking uses exponential formula
(contract-call? .flavor-flex cook u10 u5)
;; Returns: (ok u250) - bold-fire uses 10 × 5² = 250
```

### Creating Custom Profile
```clarity
;; Chef creates new taste profile
(contract-call? .flavor-flex add-taste u4 "citrus-burst" "Bright acidic notes with zesty finish")

;; Rate the new profile
(contract-call? .flavor-flex rate-taste u4 u88)
```

### Tracking Performance
```clarity
;; View your cooking statistics
(contract-call? .flavor-flex get-chef-stats tx-sender)

;; Check total revenue generated
(contract-call? .flavor-flex get-revenue)
```

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR-NO-AUTH | Caller is not authorized (not chef) |
| u101 | ERR-BAD-FLAVOR | Invalid flavor specification |
| u102 | ERR-NOT-FOUND | Taste profile doesn't exist |
| u103 | ERR-SAME-ONE | Already using specified profile |
| u104 | ERR-ID-EXISTS | Taste ID already registered |
| u105 | ERR-HALTED | System is currently halted |
| u106 | ERR-INVALID-AMOUNT | Invalid ingredient amount |
| u107 | ERR-EMPTY-NAME | Empty name provided |

## Data Structures

### Taste Profile
```clarity
{
  tag: (string-ascii 50),          ;; Short name
  notes: (string-ascii 200),       ;; Description
  live: bool,                      ;; Currently active?
  added: uint,                     ;; Block height when added
  uses: uint,                      ;; Times used
  rating: uint                     ;; Quality rating (0-100)
}
```

### Cooking Session
```clarity
{
  taste-id: uint,                  ;; Profile used
  cooker: principal,               ;; Who cooked
  when: uint,                      ;; Block height
  score: uint,                     ;; Calculated result
  ingredient-a: uint,              ;; First ingredient amount
  ingredient-b: uint,              ;; Second ingredient amount
  quality: uint                    ;; Quality score
}
```

### Chef Statistics
```clarity
{
  total-cooks: uint,               ;; Total sessions
  best-score: uint,                ;; Highest score achieved
  avg-quality: uint,               ;; Average quality
  last-cook: uint                  ;; Last session block height
}
```

## Security Considerations

1. **Authorization**: Only the designated chef can switch profiles or add new ones
2. **Input Validation**: All inputs are validated before processing
3. **Emergency Controls**: Chef can halt system if needed
4. **Immutable History**: All cooking sessions are permanently recorded

## Integration Guide

### For dApp Developers
```javascript
// Connect to contract
const contractAddress = 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.flavor-flex';

// Read active taste
const activeTaste = await callReadOnly('get-active');

// Cook a dish
await callPublic('cook', [30, 20]);

// View stats
const stats = await callReadOnly('get-chef-stats', [userAddress]);
```

## Roadmap

- [ ] Multi-ingredient support (3+ ingredients)
- [ ] Taste profile marketplace
- [ ] Community voting on ratings
- [ ] Seasonal special profiles
- [ ] Recipe NFT integration

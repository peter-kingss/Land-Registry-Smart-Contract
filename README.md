# Land Registry Smart Contract

A robust and secure Clarity smart contract for managing land registration, ownership tracking, and property transfers on the Stacks blockchain.

## Overview

This smart contract provides a decentralized land registry system that enables:
- **Land Registration** - Register new properties with location, area, and metadata
- **Ownership Management** - Track and verify land ownership
- **Secure Transfers** - Transfer land ownership between principals with validation
- **Property Updates** - Modify land metadata and information
- **Audit Trail** - Complete history of all ownership transfers with timestamps
- **Query Functions** - Safe read-only access to land information

## Features

✅ **Decentralized Ownership** - Immutable ownership records on blockchain
✅ **Transfer History** - Complete audit trail of all ownership changes
✅ **Input Validation** - Comprehensive validation of all parameters
✅ **Error Handling** - Specific error codes for all failure scenarios
✅ **Access Control** - Only owners can transfer their properties
✅ **Metadata Management** - Store and update property information

## Data Structures

### Land Map
\`\`\`
{
  land-id: uint,
  owner: principal,
  location: string-ascii,
  area: uint,
  metadata: string-ascii,
  registered-at: uint
}
\`\`\`

### Transfer History
\`\`\`
{
  from: principal,
  to: principal,
  transferred-at: uint
}
\`\`\`

## Functions

### Public Functions

#### `register-land(location, area, metadata)`
Registers a new land property.

**Parameters:**
- `location` (string-ascii) - Property location/address
- `area` (uint) - Property area in square meters
- `metadata` (string-ascii) - Additional property information

**Returns:** `(ok uint)` - Land ID of registered property
**Errors:** 
- `ERR_INVALID_LOCATION` (1) - Location is empty
- `ERR_INVALID_AREA` (2) - Area is zero or invalid
- `ERR_INVALID_METADATA` (3) - Metadata is empty

**Example:**
```clarity
(contract-call? .land-registry register-land 
  "123 Main Street, City" 
  5000 
  "Residential property with 2 bedrooms")

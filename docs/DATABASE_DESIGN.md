# Database design notes

## Entities

- `books`: bibliographic title-level metadata.
- `authors`: author directory.
- `book_authors`: junction table resolving the many-to-many book/author relationship.
- `categories`: controlled classification vocabulary.
- `book_copies`: each physical copy and its operational status.
- `members`: library borrowers.
- `users`: application identities and roles; a member account may link to a member record.
- `loans`: issue transaction for one physical copy and one member.
- `returns`: one return event per loan.
- `reservations`: member request for a title.
- `fine_policies`: effective-dated daily fine rate.
- `fines`: assessed overdue amount for a loan.
- `fine_payments`: one or more payments against a fine.
- `audit_logs`: security and administrative activity history.

## Normalization rationale

**1NF:** attributes are atomic; multiple authors are not stored as comma-separated text but in `book_authors`.

**2NF:** the junction table's author order is dependent on the full `(book_id, author_id)` key. Title metadata is stored in `books`, not repeated in `book_copies` or `loans`.

**3NF:** category names are stored once in `categories`; member attributes are stored in `members`; loan transactions reference member and copy IDs rather than repeating their descriptive attributes.

## Business rules

1. A copy can have at most one active loan at a time; issue validation checks availability and the copy status is updated by a trigger.
2. A loan due date cannot precede its issue date.
3. A return can be recorded only for an active loan and only once.
4. A returned copy becomes available unless its condition is damaged or lost.
5. Fine payment must be positive and cannot exceed the remaining fine balance.
6. A member must be active to borrow a copy.

## Design caveat

The trigger-based status update is a useful database demonstration. For concurrent production use, wrap issue/return workflows in explicit transactions and validate with row locks in a tested service procedure. Add an integration test that attempts simultaneous issuance of one copy.

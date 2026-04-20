## Incorrect SQL when aggregate functions contain conditional expressions combined with arithmetic

When a PRQL query uses a conditional expression (`case`) inside an aggregate function (e.g., `sum`) and that result is combined with arithmetic involving another aggregate (e.g., `count`), the compiler generates semantically incorrect SQL.

The full arithmetic expression should be evaluated within a single `SELECT ... GROUP BY` query, but instead the aggregate containing the conditional is extracted into a separate intermediate query. This causes the second aggregate to operate on the intermediate result set — which has already been grouped — rather than the original rows, producing wrong values.

### Example

**PRQL input:**

```elm
from employees
group {department} (aggregate {
  pct = (sum (case [is_active == true => 1, true => 0])) * 100 / (count this)
})
```

**Expected SQL** — a single query with the expression evaluated together:

```sql
SELECT
  department,
  COALESCE(SUM(CASE WHEN is_active = true THEN 1 ELSE 0 END), 0) * 100 / COUNT(*) AS pct
FROM
  employees
GROUP BY
  department
```

**Actual SQL** — the conditional aggregate is incorrectly separated:

```sql
WITH table_0 AS (
  SELECT
    department,
    COALESCE(SUM(CASE WHEN is_active = true THEN 1 ELSE 0 END), 0) AS _expr_0,
    is_active
  FROM
    employees
)
SELECT
  department,
  _expr_0 * 100 / COUNT(*) AS pct
FROM
  table_0
GROUP BY
  department
```

In the incorrect output, `COUNT(*)` counts intermediate rows (one per group after the first aggregation) instead of original employee rows, yielding wrong percentages.

### Constraints

- The fix must not break cases where a conditional expression legitimately needs a separate query (e.g., when `case` is used as a `GROUP BY` column rather than inside an aggregate function).
- All existing tests must continue to pass.

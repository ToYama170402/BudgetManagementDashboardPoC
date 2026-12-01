-- 班ごとの予算
SELECT
  groups.name,
  SUM(amount) as Income
FROM budget_transactions
LEFT JOIN groups ON budget_transactions.GroupId = groups.Id
WHERE isincome = true and fiscalyear_year = 2026
GROUP BY groups.name, GroupId
ORDER BY GroupId;

-- 班ごとの支出
SELECT
  groups.name,
  SUM(amount) as Expense
FROM budget_transactions
LEFT JOIN groups ON budget_transactions.GroupId = groups.Id
WHERE isincome = false AND fiscalyear_year = 2026
GROUP BY groupid, groups.name;

-- 班ごとの残予算
SELECT
  groups.name,
  SUM(case when IsIncome then Amount else -Amount end) as Net
FROM budget_transactions
LEFT JOIN groups ON budget_transactions.GroupId = groups.Id
WHERE fiscalyear_year = 2026
GROUP BY groups.name, GroupId
ORDER BY GroupId;

-- 班ごとの収支
SELECT
  groups.name,
  SUM(case when IsIncome then Amount else 0 end) as Income,
  SUM(case when IsIncome then 0 else Amount end) as Expense,
  SUM(case when IsIncome then Amount else -Amount end) as Net
FROM budget_transactions
LEFT JOIN groups ON budget_transactions.GroupId = groups.Id
WHERE fiscalyear_year = 2026
GROUP BY groups.name, GroupId
ORDER BY GroupId;

-- Pendingなリクエストの件数
SELECT
  COUNT(*) as PendingCount
FROM request_status_changes as rsc1
LEFT JOIN request_status_changes as rsc2
  ON rsc1.BudgetRequestId = rsc2.BudgetRequestId
  AND rsc1.ChangedAt < rsc2.ChangedAt
LEFT JOIN budget_requests as br ON rsc1.BudgetRequestId = br.Id
WHERE rsc1.changedstatus = 'Pending'
  AND br.FiscalYear_Year = 2026
  AND rsc2.Id IS NULL;

-- Pendingなリクエスト
SELECT
  br.requestdate,
  groups.name,
  users.name as requester,
  br.amount,
  br.description
FROM request_status_changes as rsc1
LEFT JOIN request_status_changes as rsc2
  ON rsc1.BudgetRequestId = rsc2.BudgetRequestId
  AND rsc1.ChangedAt < rsc2.ChangedAt
LEFT JOIN budget_requests as br ON rsc1.BudgetRequestId = br.Id
LEFT JOIN groups ON br.GroupId = groups.Id
LEFT JOIN users ON br.UserId = users.Id
WHERE rsc1.changedstatus = 'Pending'
  AND br.FiscalYear_Year = 2026
  AND rsc2.Id IS NULL
ORDER BY br.requestdate;
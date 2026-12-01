insert into GROUPS (
  Id,
  Name
) select
  i,
  concat('Group ', i)
from generate_series(1, 10) as s(i);

insert into USERS(
  Id,
  Name,
  DiscordUserId,
  GroupId,
  Role,
  IsActive
) select
  i,
  concat('User ', GROUPS.Id),
  (random() * 1000000)::int,
  GROUPS.Id,
  'User',
  true
from GROUPS, generate_series(1, 5) as s(i)
where GROUPS.Id = s.i;

insert into BUDGET_REQUESTS(
  UserId,
  Amount,
  FiscalYear_Year,
  FiscalYear_StartMonth,
  RequestDate,
  Description,
  GroupId
) select
  USERS.Id,
  (random() * 1000)::decimal(10,2),
  fy.year,
  6,
  (fy.year || '-06-01')::date + (random() * 365)::int,
  concat('Request ', s.i),
  USERS.GroupId
from USERS, generate_series(1, 5) as s(i), generate_series(2023, 2026) as fy(year);

insert into REQUEST_EVIDENCES(
  FilePath,
  BudgetRequestId
) select
  concat('/path/to/evidence_', s.i, '.jpg'),
  BUDGET_REQUESTS.Id
from BUDGET_REQUESTS, generate_series(1, 3) as s(i);

-- 全リクエストをPendingにする
insert into REQUEST_STATUS_CHANGES(
  ChangedStatus,
  ChangedAt,
  BudgetRequestId
) select
  'Pending',
  RequestDate,
  BUDGET_REQUESTS.Id
from BUDGET_REQUESTS;

-- Pendingなリクエストの8割を処理し、処理対象の30%のリクエストをApproved、25%をCanceled、残りをRejectedにする
insert into REQUEST_STATUS_CHANGES(
  ChangedStatus,
  ChangedAt,
  BudgetRequestId
) select
  case when random > 0.3 then 'Approved'
    when random > 0.25 then 'Canceled'
    else 'Rejected' end,
  ProcessingRequests.ChangedAt + (random() * 30)::int,
  ProcessingRequests.BudgetRequestId
from (
  select
    Id,
    random() as random,
    ChangedAt,
    BudgetRequestId
  from REQUEST_STATUS_CHANGES
  where ChangedStatus = 'Pending' and random() < 0.8
) as ProcessingRequests;

-- ApprovedなリクエストをBUDGET_TRANSACTIONSに変換する
insert into BUDGET_TRANSACTIONS(
  Amount,
  FiscalYear_Year,
  FiscalYear_StartMonth,
  TransactionDate,
  IsIncome,
  GroupId
) select
  BUDGET_REQUESTS.Amount,
  BUDGET_REQUESTS.FiscalYear_Year,
  BUDGET_REQUESTS.FiscalYear_StartMonth,
  current_date - (random() * 30)::int,
  false,
  BUDGET_REQUESTS.GroupId
from BUDGET_REQUESTS
join REQUEST_STATUS_CHANGES on BUDGET_REQUESTS.Id = REQUEST_STATUS_CHANGES.BudgetRequestId
where REQUEST_STATUS_CHANGES.ChangedStatus = 'Approved';

-- Approvedなリクエストの一部をApprovalCancelledにする
insert into REQUEST_STATUS_CHANGES(
  ChangedStatus,
  ChangedAt,
  BudgetRequestId
) select
  'ApprovalCancelled',
  ApprovedRequests.ChangedAt + (random() * 30)::int,
  ApprovedRequests.BudgetRequestId
from (
  select
    Id,
    random() as random,
    ChangedAt,
    BudgetRequestId
  from REQUEST_STATUS_CHANGES
  where ChangedStatus = 'Approved' and random() < 0.2
) as ApprovedRequests;

-- ApprovalCancelledなリクエストに対応するBUDGET_TRANSACTIONSを削除する
-- DBの整合性を保つためにこの操作が必要になるのはDB設計の悪手だと言える
delete from BUDGET_TRANSACTIONS
where Id in (
  select bt.Id
  from BUDGET_TRANSACTIONS as bt
  join REQUEST_STATUS_CHANGES as rsc on bt.Id = rsc.BudgetRequestId
  where rsc.ChangedStatus = 'ApprovalCancelled'
);

-- 全予算取引の合計金額に基づいて、各グループに対して最初の予算割り当てを生成する
insert into BUDGET_TRANSACTIONS(
  Amount,
  FiscalYear_Year,
  FiscalYear_StartMonth,
  TransactionDate,
  IsIncome,
  GroupId
) select
  TotalAmount + (random() * 10000)::decimal(10,2),
  ApprovedRequests.FiscalYear_Year,
  6,
  (ApprovedRequests.FiscalYear_Year || '-06-01')::date,
  true,
  ApprovedRequests.GroupId
from (
  select
    br.FiscalYear_Year,
    br.GroupId,
    sum(br.Amount) as TotalAmount
  from
    REQUEST_STATUS_CHANGES as bsc
  join BUDGET_REQUESTS as br
    on bsc.BudgetRequestId = br.Id
  where bsc.ChangedStatus = 'Approved'
  group by br.GroupId, br.FiscalYear_Year
) as ApprovedRequests;
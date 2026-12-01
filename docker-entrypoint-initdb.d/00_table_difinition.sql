create table GROUPS (
  Id int primary key,
  Name varchar(255) unique not null
);

create table USERS (
  Id int primary key,
  Name varchar(255) not null,
  DiscordUserId int unique not null,
  GroupId int not null,
  foreign key (GroupId) references GROUPS(Id),
  Role varchar(255) not null,
  IsActive bool not null
);

create table BUDGET_TRANSACTIONS (
  Id serial primary key,
  Amount int not null,
  FiscalYear_Year int not null,
  FiscalYear_StartMonth int not null,
  TransactionDate date not null,
  IsIncome bool not null,
  GroupId int not null,
  foreign key (GroupId) references GROUPS(Id)
);

create table BUDGET_REQUESTS (
  Id serial primary key,
  UserId int not null,
  foreign key (UserId) references USERS(Id),
  Amount int not null,
  FiscalYear_Year int not null,
  FiscalYear_StartMonth int not null,
  RequestDate date not null,
  Description varchar(255) not null,
  GroupId int not null,
  foreign key (GroupId) references GROUPS(Id)
);

create table REQUEST_EVIDENCES (
  Id serial primary key,
  FilePath varchar(255) not null,
  BudgetRequestId int not null,
  foreign key (BudgetRequestId) references BUDGET_REQUESTS(Id)
);

create table REQUEST_STATUS_CHANGES (
  Id serial primary key,
  ChangedStatus varchar(255) not null,
  ChangedAt date not null,
  BudgetRequestId int not null,
  foreign key (BudgetRequestId) references BUDGET_REQUESTS(Id)
);

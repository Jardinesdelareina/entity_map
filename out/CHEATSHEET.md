# Шпаргалка системного аналитика: сущности и связи (Entity Map)

_Сгенерировано 2026-12-30 12:50 из дампов: crs_dump.sql, demo_dump.sql, pulse_dump.sql, qual_dump.sql, schedule_dump.sql_

Интерактивная версия: [entity_map.html](entity_map.html) · Mermaid: [mermaid_all.md](mermaid_all.md) · Машинально-читаемая модель: [entity_map.json](entity_map.json)

Легенда: **PK** — первичный ключ · **FK** — внешний ключ (ссылка) · **UK** — уникальный · `→ Таблица` — целевая сущность ссылки.

## Кросс-системные связи (сквозные сущности)

| Откуда | Колонка | Куда | Тип | Основание |
|---|---|---|---|---|
| crs.**ReturnedWaste** (Возвратные отходы) | `productionStageNum` | schedule.**AggregateAssignment** (Назначение на агрегат (суточное)) | 1:N | логическая (low). стадия производства возвратных отходов ↔ назначение на агрегат |
| pulse.**Downtime** (Факт простоя оборудования) | `equipmentCode` | crs.**RefAggregate** (Справочник агрегатов/оборудования) | 1:N | логическая (high). агрегат: единый код оборудования |
| pulse.**PerformanceOperSeqMaterial** (Материал серии операции) | `pmdlMaterialCode` | crs.**Material** (Материал / номенклатура (справ.)) | 1:N | логическая (high). код материала операции из справочника ЕДИС/PMDL |
| pulse.**PerformanceOperSeqMaterial** (Материал серии операции) | `orderNumber` | schedule.**OrderProduction** (Производственный заказ) | 1:N | логическая (medium). материал операции мониторинга ведётся по заказу |
| pulse.**TechnicalMetricRecord** (Запись технических метрик) | `coilId` | crs.**Unit** (Единица хранения (ЕДИ) — рулон/пачка/лист) | 1:N | логическая (medium). рулон: coilId ~ unitKey ЕДИ |
| pulse.**WorkOperation** (Рабочая операция (прокатка рулона)) | `equipmentCode` | crs.**RefAggregate** (Справочник агрегатов/оборудования) | 1:N | логическая (high). агрегат: единый код оборудования |
| pulse.**WorkOperation** (Рабочая операция (прокатка рулона)) | `coilId` | crs.**Unit** (Единица хранения (ЕДИ) — рулон/пачка/лист) | 1:N | логическая (medium). рулон: coilId мониторинга ~ unitKey ЕДИ ЦХП |
| qual.**Cert** (Сертификат качества) | `customerOrderNumber` | schedule.**OrderClient** (Заказ клиента (внутр.)) | 1:N | логическая (medium). номер заказа клиента в сертификате |
| qual.**Cert** (Сертификат качества) | `productionOrderNumber` | schedule.**OrderProduction** (Производственный заказ) | 1:N | логическая (medium). номер производственного заказа в сертификате |
| qual.**QualOper** (Операция контроля качества) | `pmdlOperCode` | crs.**Oper** (Производственная операция (ЦХП)) | 1:N | логическая (high). код производственной операции из ЦХП |
| qual.**QualUnit** (Единица качества (рулон в контуре УК)) | `pmdlMaterialCode` | crs.**Material** (Материал / номенклатура (справ.)) | 1:N | логическая (high). код материала из общего справочника ЕДИС/PMDL |
| qual.**QualUnit** (Единица качества (рулон в контуре УК)) | `unitId` | crs.**Unit** (Единица хранения (ЕДИ) — рулон/пачка/лист) | 1:N | логическая (confirmed). qual хранит id единицы хранения (ЕДИ) из ЦХП |
| qual.**QualUnit** (Единица качества (рулон в контуре УК)) | `customerOrderNum` | schedule.**OrderClient** (Заказ клиента (внутр.)) | 1:N | логическая (medium). заказ клиента у единицы качества |
| qual.**QualUnitBatch** (Партия единиц качества) | `pmdlMaterialCode` | crs.**Material** (Материал / номенклатура (справ.)) | 1:N | логическая (high). код материала партии из ЕДИС/PMDL |
| qual.**TechnologicalProtocol** (Технологический протокол) | `coilId` | pulse.**WorkOperation** (Рабочая операция (прокатка рулона)) | 1:N | логическая (medium). техпротокол качества привязан к прокатке рулона |
| qual.**UnitAttest** (Аттестация ЕДИ (перемаркировка)) | `customerOrderNum` | schedule.**OrderClient** (Заказ клиента (внутр.)) | 1:N | логическая (medium). перемаркировка ЕДИ под новый заказ клиента |
| schedule.**DailyAggregatePlan** (Суточный план по агрегату) | `equipmentCode` | crs.**RefAggregate** (Справочник агрегатов/оборудования) | 1:N | логическая (high). агрегат суточного плана — из справочника оборудования |
| schedule.**MonthlyProductionScheduleItem** (Позиция месячного плана) | `equipmentCode` | crs.**RefAggregate** (Справочник агрегатов/оборудования) | 1:N | логическая (high). агрегат позиции месячного плана |
| schedule.**PackingList** (Упаковочный лист) | `qualityCertificateId` | qual.**Cert** (Сертификат качества) | 1:N | логическая (confirmed). упаковочный лист ссылается на сертификат качества |
| schedule.**QualityCertificateStub** (Заглушка сертификата качества) | `number` | qual.**Cert** (Сертификат качества) | 1:N | логическая (medium). заглушка сертификата в графиковании: номер сертификата качества |

## ЦХП (crs) (`crs`) — 74 сущностей

### Документы

<details><summary><code><b>AccompanyingDocument</b></code> — Сопроводительный документ <sub>(8 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `receiptDocId` | bigint | FK→[Doc](#crs-doc) NOT NULL |  |
| `fileName` | varchar(256) | NOT NULL |  |
| `fileInStorageId` | uuid | NOT NULL |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>Doc</b></code> — Документ СУПП (заказ/требование/отгрузка) <sub>(149 атр., 9 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `pmdlDocCode` | varchar(128) | NOT NULL |  |
| `userId` | varchar(256) |  |  |
| `docNum` | varchar(256) | NOT NULL | Номер документа |
| `docDate` | timestamptz | NOT NULL | Дата документа |
| `prodDate` | date | NOT NULL |  |
| `shift` | integer | NOT NULL | Номер смены |
| `crew` | varchar(10) | NOT NULL | Бригада |
| `pmdlStatusCodeList` | text |  |  |
| `pmdlStatusCodeLocalizeList` | text |  |  |
| `statusDate` | timestamptz |  |  |
| `statusUserId` | varchar(256) |  |  |
| `pmdlShopCode` | varchar(64) |  |  |
| `shipId` | bigint | FK→[Doc](#crs-doc) |  |
| `linkToShipId` | bigint |  |  |
| `linkToReqId` | bigint |  |  |
| `linkToReqIdValid` | boolean | NOT NULL |  |
| `versionNum` | integer | NOT NULL |  |
| `isActualVer` | boolean | NOT NULL |  |
| `inventZoneCode` | varchar(64) |  |  |
| `isBlock` | boolean | NOT NULL |  |
| `isProcessing` | boolean | NOT NULL |  |
| `prDS1` | text |  |  |
| `prDS2` | text |  |  |
| `prDS3` | text |  |  |
| `prDS4` | text |  |  |
| `prDS5` | text |  |  |
| `prDS6` | text |  |  |
| `prDS7` | text |  |  |
| `prDS8` | text |  |  |
| `prDS9` | text |  |  |
| `prDS10` | text |  |  |
| `prDS11` | text |  |  |
| `prDS12` | text |  |  |
| `prDS13` | text |  |  |
| `prDS14` | text |  |  |
| `prDS15` | text |  |  |
| `prDS16` | text |  |  |
| `prDS17` | text |  |  |
| `prDS18` | text |  |  |
| `prDS19` | text |  |  |
| `prDS20` | text |  |  |
| `prDI1` | bigint |  |  |
| `prDI2` | bigint |  |  |
| `prDI3` | bigint |  |  |
| `prDI4` | bigint |  |  |
| `prDI5` | bigint |  |  |
| `prDI6` | bigint |  |  |
| `prDI7` | bigint |  |  |
| `prDI8` | bigint |  |  |
| `prDI9` | bigint |  |  |
| `prDI10` | bigint |  |  |
| `prDI11` | bigint |  |  |
| `prDI12` | bigint |  |  |
| `prDI13` | bigint |  |  |
| `prDI14` | bigint |  |  |
| `prDI15` | bigint |  |  |
| `prDI16` | bigint |  |  |
| `prDI17` | bigint |  |  |
| `prDI18` | bigint |  |  |
| `prDI19` | bigint |  |  |
| `prDI20` | bigint |  |  |
| `prDF1` | numeric(18,6) |  |  |
| `prDF2` | numeric(18,6) |  |  |
| `prDF3` | numeric(18,6) |  |  |
| `prDF4` | numeric(18,6) |  |  |
| `prDF5` | numeric(18,6) |  |  |
| `prDF6` | numeric(18,6) |  |  |
| `prDF7` | numeric(18,6) |  |  |
| `prDF8` | numeric(18,6) |  |  |
| `prDF9` | numeric(18,6) |  |  |
| `prDF10` | numeric(18,6) |  |  |
| `prDF11` | numeric(18,6) |  |  |
| `prDF12` | numeric(18,6) |  |  |
| `prDF13` | numeric(18,6) |  |  |
| `prDF14` | numeric(18,6) |  |  |
| `prDF15` | numeric(18,6) |  |  |
| `prDF16` | numeric(18,6) |  |  |
| `prDF17` | numeric(18,6) |  |  |
| `prDF18` | numeric(18,6) |  |  |
| `prDF19` | numeric(18,6) |  |  |
| `prDF20` | numeric(18,6) |  |  |
| `prDT1` | timestamptz |  |  |
| `prDT2` | timestamptz |  |  |
| `prDT3` | timestamptz |  |  |
| `prDT4` | timestamptz |  |  |
| `prDT5` | timestamptz |  |  |
| `prDT6` | timestamptz |  |  |
| `prDT7` | timestamptz |  |  |
| `prDT8` | timestamptz |  |  |
| `prDT9` | timestamptz |  |  |
| `prDT10` | timestamptz |  |  |
| `prDT11` | timestamptz |  |  |
| `prDT12` | timestamptz |  |  |
| `prDT13` | timestamptz |  |  |
| `prDT14` | timestamptz |  |  |
| `prDT15` | timestamptz |  |  |
| `prDT16` | timestamptz |  |  |
| `prDT17` | timestamptz |  |  |
| `prDT18` | timestamptz |  |  |
| `prDT19` | timestamptz |  |  |
| `prDT20` | timestamptz |  |  |
| `prDD1` | date |  |  |
| `prDD2` | date |  |  |
| `prDD3` | date |  |  |
| `prDD4` | date |  |  |
| `prDD5` | date |  |  |
| `prDD6` | date |  |  |
| `prDD7` | date |  |  |
| `prDD8` | date |  |  |
| `prDD9` | date |  |  |
| `prDD10` | date |  |  |
| `prDD11` | date |  |  |
| `prDD12` | date |  |  |
| `prDD13` | date |  |  |
| `prDD14` | date |  |  |
| `prDD15` | date |  |  |
| `prDD16` | date |  |  |
| `prDD17` | date |  |  |
| `prDD18` | date |  |  |
| `prDD19` | date |  |  |
| `prDD20` | date |  |  |
| `prDB1` | boolean |  |  |
| `prDB2` | boolean |  |  |
| `prDB3` | boolean |  |  |
| `prDB4` | boolean |  |  |
| `prDB5` | boolean |  |  |
| `prDB6` | boolean |  |  |
| `prDB7` | boolean |  |  |
| `prDB8` | boolean |  |  |
| `prDB9` | boolean |  |  |
| `prDB10` | boolean |  |  |
| `prDB11` | boolean |  |  |
| `prDB12` | boolean |  |  |
| `prDB13` | boolean |  |  |
| `prDB14` | boolean |  |  |
| `prDB15` | boolean |  |  |
| `prDB16` | boolean |  |  |
| `prDB17` | boolean |  |  |
| `prDB18` | boolean |  |  |
| `prDB19` | boolean |  |  |
| `prDB20` | boolean |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `isFullyReceipted` | boolean | NOT NULL |  |
| `pmdlFromShopCode` | varchar(64) |  |  |
| `isDocSended` | boolean | NOT NULL |  |

</details>

<details><summary><code><b>DocAttr</b></code> — Атрибут документа <sub>(15 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `docId` | bigint | FK→[Doc](#crs-doc) NOT NULL | Идентификатор документа |
| `pmdlGlobalAttrCode` | varchar(64) | NOT NULL |  |
| `pmdlLocalAttrCode` | varchar(353) | NOT NULL |  |
| `prName` | varchar(64) |  |  |
| `valS` | text |  |  |
| `valI` | bigint |  |  |
| `valF` | numeric(18,6) |  |  |
| `valT` | timestamptz |  |  |
| `valD` | date |  |  |
| `valB` | boolean |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>DocPos</b></code> — Позиция документа <sub>(158 атр., 16 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `docId` | bigint | FK→[Doc](#crs-doc) NOT NULL | Идентификатор документа |
| `num` | varchar(512) | NOT NULL | Номер |
| `seqNum` | bigint |  | Порядковый номер |
| `isActive` | boolean | NOT NULL |  |
| `isPart` | boolean | NOT NULL |  |
| `parentId` | bigint | FK→[DocPos](#crs-docpos) |  |
| `lastStatusId` | bigint | FK→[DocPosStatus](#crs-docposstatus) |  |
| `pmdlStatusCode` | varchar(64) |  |  |
| `pmdlStatusCodeLocalize` | varchar(512) |  |  |
| `statusDate` | timestamptz |  |  |
| `prodDate` | date |  |  |
| `shift` | integer |  | Номер смены |
| `crew` | varchar(10) |  | Бригада |
| `statusUserId` | varchar(256) |  |  |
| `reqPosId` | bigint | FK→[DocPos](#crs-docpos) |  |
| `shipPosId` | bigint | FK→[DocPos](#crs-docpos) |  |
| `linkToShipPosId` | bigint |  |  |
| `linkToReqPosId` | bigint |  |  |
| `linkToInputPos` | bigint |  |  |
| `isLinkShipped` | boolean | NOT NULL |  |
| `inventModeChange` | varchar(32) |  |  |
| `reqCount` | integer |  |  |
| `reqTotal` | numeric(18,6) |  |  |
| `reqRecepCount` | integer |  |  |
| `reqRecepTotal` | numeric(18,6) |  |  |
| `reqShipCount` | integer |  |  |
| `reqShipTotal` | numeric(18,6) |  |  |
| `unitGroupNum` | integer |  |  |
| `prDS1` | text |  |  |
| `prDS2` | text |  |  |
| `prDS3` | text |  |  |
| `prDS4` | text |  |  |
| `prDS5` | text |  |  |
| `prDS6` | text |  |  |
| `prDS7` | text |  |  |
| `prDS8` | text |  |  |
| `prDS9` | text |  |  |
| `prDS10` | text |  |  |
| `prDS11` | text |  |  |
| `prDS12` | text |  |  |
| `prDS13` | text |  |  |
| `prDS14` | text |  |  |
| `prDS15` | text |  |  |
| `prDS16` | text |  |  |
| `prDS17` | text |  |  |
| `prDS18` | text |  |  |
| `prDS19` | text |  |  |
| `prDS20` | text |  |  |
| `prDI1` | bigint |  |  |
| `prDI2` | bigint |  |  |
| `prDI3` | bigint |  |  |
| `prDI4` | bigint |  |  |
| `prDI5` | bigint |  |  |
| `prDI6` | bigint |  |  |
| `prDI7` | bigint |  |  |
| `prDI8` | bigint |  |  |
| `prDI9` | bigint |  |  |
| `prDI10` | bigint |  |  |
| `prDI11` | bigint |  |  |
| `prDI12` | bigint |  |  |
| `prDI13` | bigint |  |  |
| `prDI14` | bigint |  |  |
| `prDI15` | bigint |  |  |
| `prDI16` | bigint |  |  |
| `prDI17` | bigint |  |  |
| `prDI18` | bigint |  |  |
| `prDI19` | bigint |  |  |
| `prDI20` | bigint |  |  |
| `prDF1` | numeric(18,6) |  |  |
| `prDF2` | numeric(18,6) |  |  |
| `prDF3` | numeric(18,6) |  |  |
| `prDF4` | numeric(18,6) |  |  |
| `prDF5` | numeric(18,6) |  |  |
| `prDF6` | numeric(18,6) |  |  |
| `prDF7` | numeric(18,6) |  |  |
| `prDF8` | numeric(18,6) |  |  |
| `prDF9` | numeric(18,6) |  |  |
| `prDF10` | numeric(18,6) |  |  |
| `prDF11` | numeric(18,6) |  |  |
| `prDF12` | numeric(18,6) |  |  |
| `prDF13` | numeric(18,6) |  |  |
| `prDF14` | numeric(18,6) |  |  |
| `prDF15` | numeric(18,6) |  |  |
| `prDF16` | numeric(18,6) |  |  |
| `prDF17` | numeric(18,6) |  |  |
| `prDF18` | numeric(18,6) |  |  |
| `prDF19` | numeric(18,6) |  |  |
| `prDF20` | numeric(18,6) |  |  |
| `prDT1` | timestamptz |  |  |
| `prDT2` | timestamptz |  |  |
| `prDT3` | timestamptz |  |  |
| `prDT4` | timestamptz |  |  |
| `prDT5` | timestamptz |  |  |
| `prDT6` | timestamptz |  |  |
| `prDT7` | timestamptz |  |  |
| `prDT8` | timestamptz |  |  |
| `prDT9` | timestamptz |  |  |
| `prDT10` | timestamptz |  |  |
| `prDT11` | timestamptz |  |  |
| `prDT12` | timestamptz |  |  |
| `prDT13` | timestamptz |  |  |
| `prDT14` | timestamptz |  |  |
| `prDT15` | timestamptz |  |  |
| `prDT16` | timestamptz |  |  |
| `prDT17` | timestamptz |  |  |
| `prDT18` | timestamptz |  |  |
| `prDT19` | timestamptz |  |  |
| `prDT20` | timestamptz |  |  |
| `prDD1` | date |  |  |
| `prDD2` | date |  |  |
| `prDD3` | date |  |  |
| `prDD4` | date |  |  |
| `prDD5` | date |  |  |
| `prDD6` | date |  |  |
| `prDD7` | date |  |  |
| `prDD8` | date |  |  |
| `prDD9` | date |  |  |
| `prDD10` | date |  |  |
| `prDD11` | date |  |  |
| `prDD12` | date |  |  |
| `prDD13` | date |  |  |
| `prDD14` | date |  |  |
| `prDD15` | date |  |  |
| `prDD16` | date |  |  |
| `prDD17` | date |  |  |
| `prDD18` | date |  |  |
| `prDD19` | date |  |  |
| `prDD20` | date |  |  |
| `prDB1` | boolean |  |  |
| `prDB2` | boolean |  |  |
| `prDB3` | boolean |  |  |
| `prDB4` | boolean |  |  |
| `prDB5` | boolean |  |  |
| `prDB6` | boolean |  |  |
| `prDB7` | boolean |  |  |
| `prDB8` | boolean |  |  |
| `prDB9` | boolean |  |  |
| `prDB10` | boolean |  |  |
| `prDB11` | boolean |  |  |
| `prDB12` | boolean |  |  |
| `prDB13` | boolean |  |  |
| `prDB14` | boolean |  |  |
| `prDB15` | boolean |  |  |
| `prDB16` | boolean |  |  |
| `prDB17` | boolean |  |  |
| `prDB18` | boolean |  |  |
| `prDB19` | boolean |  |  |
| `prDB20` | boolean |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `isCreateReception` | boolean |  |  |
| `deputyPosId` | bigint | FK→[DocPos](#crs-docpos) |  |
| `isDeputyPos` | boolean | NOT NULL |  |
| `isAnnounceInWork` | boolean | NOT NULL |  |
| `isDocPosSended` | boolean | NOT NULL |  |

</details>

<details><summary><code><b>DocPosAttr</b></code> — Атрибут позиции документа <sub>(15 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `docPosId` | bigint | FK→[DocPos](#crs-docpos) NOT NULL |  |
| `pmdlGlobalAttrCode` | varchar(64) | NOT NULL |  |
| `pmdlLocalAttrCode` | varchar(353) | NOT NULL |  |
| `prName` | varchar(64) |  |  |
| `valS` | text |  |  |
| `valI` | bigint |  |  |
| `valF` | numeric(18,6) |  |  |
| `valT` | timestamptz |  |  |
| `valD` | date |  |  |
| `valB` | boolean |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>DocPosLimitUnit</b></code> — Лимит позиции по ЕДИ <sub>(13 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `pmdlDocMaterialCode` | varchar(224) | NOT NULL |  |
| `docPosId` | bigint | FK→[DocPos](#crs-docpos) NOT NULL |  |
| `typeAttr` | varchar(32) | NOT NULL |  |
| `pmdlGlobalAttrCode` | varchar(64) | NOT NULL |  |
| `pmdlLocalAttrCode` | varchar(353) | NOT NULL |  |
| `groupNum` | integer | NOT NULL |  |
| `operator` | varchar(32) | NOT NULL |  |
| `constVal` | text |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>DocPosStatus</b></code> — Статус позиции документа <sub>(144 атр., 11 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `docPosStatusIdPrev` | bigint | FK→[DocPosStatus](#crs-docposstatus) |  |
| `docId` | bigint | FK→[Doc](#crs-doc) NOT NULL | Идентификатор документа |
| `docPosId` | bigint | FK→[DocPos](#crs-docpos) NOT NULL |  |
| `groupId` | bigint | NOT NULL |  |
| `isLock` | boolean | NOT NULL |  |
| `isAutoStatus` | boolean | NOT NULL |  |
| `isCreatePos` | boolean | NOT NULL |  |
| `pmdlStatusCode` | varchar(64) | NOT NULL |  |
| `pmdlStatusCodeLocalize` | varchar(512) | NOT NULL |  |
| `state` | varchar(32) | NOT NULL | Состояние |
| `date` | timestamptz | NOT NULL |  |
| `prodDate` | date | NOT NULL |  |
| `shift` | integer | NOT NULL | Номер смены |
| `crew` | varchar(10) | NOT NULL | Бригада |
| `userId` | varchar(256) | NOT NULL |  |
| `isEditUnit` | boolean | NOT NULL |  |
| `operId` | bigint | FK→[Oper](#crs-oper) |  |
| `prDS1` | text |  |  |
| `prDS2` | text |  |  |
| `prDS3` | text |  |  |
| `prDS4` | text |  |  |
| `prDS5` | text |  |  |
| `prDS6` | text |  |  |
| `prDS7` | text |  |  |
| `prDS8` | text |  |  |
| `prDS9` | text |  |  |
| `prDS10` | text |  |  |
| `prDS11` | text |  |  |
| `prDS12` | text |  |  |
| `prDS13` | text |  |  |
| `prDS14` | text |  |  |
| `prDS15` | text |  |  |
| `prDS16` | text |  |  |
| `prDS17` | text |  |  |
| `prDS18` | text |  |  |
| `prDS19` | text |  |  |
| `prDS20` | text |  |  |
| `prDI1` | bigint |  |  |
| `prDI2` | bigint |  |  |
| `prDI3` | bigint |  |  |
| `prDI4` | bigint |  |  |
| `prDI5` | bigint |  |  |
| `prDI6` | bigint |  |  |
| `prDI7` | bigint |  |  |
| `prDI8` | bigint |  |  |
| `prDI9` | bigint |  |  |
| `prDI10` | bigint |  |  |
| `prDI11` | bigint |  |  |
| `prDI12` | bigint |  |  |
| `prDI13` | bigint |  |  |
| `prDI14` | bigint |  |  |
| `prDI15` | bigint |  |  |
| `prDI16` | bigint |  |  |
| `prDI17` | bigint |  |  |
| `prDI18` | bigint |  |  |
| `prDI19` | bigint |  |  |
| `prDI20` | bigint |  |  |
| `prDF1` | numeric(18,6) |  |  |
| `prDF2` | numeric(18,6) |  |  |
| `prDF3` | numeric(18,6) |  |  |
| `prDF4` | numeric(18,6) |  |  |
| `prDF5` | numeric(18,6) |  |  |
| `prDF6` | numeric(18,6) |  |  |
| `prDF7` | numeric(18,6) |  |  |
| `prDF8` | numeric(18,6) |  |  |
| `prDF9` | numeric(18,6) |  |  |
| `prDF10` | numeric(18,6) |  |  |
| `prDF11` | numeric(18,6) |  |  |
| `prDF12` | numeric(18,6) |  |  |
| `prDF13` | numeric(18,6) |  |  |
| `prDF14` | numeric(18,6) |  |  |
| `prDF15` | numeric(18,6) |  |  |
| `prDF16` | numeric(18,6) |  |  |
| `prDF17` | numeric(18,6) |  |  |
| `prDF18` | numeric(18,6) |  |  |
| `prDF19` | numeric(18,6) |  |  |
| `prDF20` | numeric(18,6) |  |  |
| `prDT1` | timestamptz |  |  |
| `prDT2` | timestamptz |  |  |
| `prDT3` | timestamptz |  |  |
| `prDT4` | timestamptz |  |  |
| `prDT5` | timestamptz |  |  |
| `prDT6` | timestamptz |  |  |
| `prDT7` | timestamptz |  |  |
| `prDT8` | timestamptz |  |  |
| `prDT9` | timestamptz |  |  |
| `prDT10` | timestamptz |  |  |
| `prDT11` | timestamptz |  |  |
| `prDT12` | timestamptz |  |  |
| `prDT13` | timestamptz |  |  |
| `prDT14` | timestamptz |  |  |
| `prDT15` | timestamptz |  |  |
| `prDT16` | timestamptz |  |  |
| `prDT17` | timestamptz |  |  |
| `prDT18` | timestamptz |  |  |
| `prDT19` | timestamptz |  |  |
| `prDT20` | timestamptz |  |  |
| `prDD1` | date |  |  |
| `prDD2` | date |  |  |
| `prDD3` | date |  |  |
| `prDD4` | date |  |  |
| `prDD5` | date |  |  |
| `prDD6` | date |  |  |
| `prDD7` | date |  |  |
| `prDD8` | date |  |  |
| `prDD9` | date |  |  |
| `prDD10` | date |  |  |
| `prDD11` | date |  |  |
| `prDD12` | date |  |  |
| `prDD13` | date |  |  |
| `prDD14` | date |  |  |
| `prDD15` | date |  |  |
| `prDD16` | date |  |  |
| `prDD17` | date |  |  |
| `prDD18` | date |  |  |
| `prDD19` | date |  |  |
| `prDD20` | date |  |  |
| `prDB1` | boolean |  |  |
| `prDB2` | boolean |  |  |
| `prDB3` | boolean |  |  |
| `prDB4` | boolean |  |  |
| `prDB5` | boolean |  |  |
| `prDB6` | boolean |  |  |
| `prDB7` | boolean |  |  |
| `prDB8` | boolean |  |  |
| `prDB9` | boolean |  |  |
| `prDB10` | boolean |  |  |
| `prDB11` | boolean |  |  |
| `prDB12` | boolean |  |  |
| `prDB13` | boolean |  |  |
| `prDB14` | boolean |  |  |
| `prDB15` | boolean |  |  |
| `prDB16` | boolean |  |  |
| `prDB17` | boolean |  |  |
| `prDB18` | boolean |  |  |
| `prDB19` | boolean |  |  |
| `prDB20` | boolean |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `pmdlStatusChangeCode` | varchar(192) | NOT NULL |  |
| `isLinkShipped` | boolean | NOT NULL |  |

</details>

<details><summary><code><b>DocPosStatusAttr</b></code> — Атрибут статуса позиции <sub>(16 атр., 3 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `docPosStatusId` | bigint | FK→[DocPosStatus](#crs-docposstatus) NOT NULL |  |
| `prevStatusAttrId` | bigint | FK→[DocPosStatusAttr](#crs-docposstatusattr) |  |
| `pmdlGlobalAttrCode` | varchar(64) | NOT NULL |  |
| `pmdlLocalAttrCode` | varchar(353) | NOT NULL |  |
| `prName` | varchar(64) |  |  |
| `valS` | text |  |  |
| `valI` | bigint |  |  |
| `valF` | numeric(18,6) |  |  |
| `valT` | timestamptz |  |  |
| `valD` | date |  |  |
| `valB` | boolean |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>DocPosUnit</b></code> — ЕДИ в позиции документа <sub>(144 атр., 6 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `docId` | bigint | FK→[Doc](#crs-doc) NOT NULL | Идентификатор документа |
| `docPosStatusId` | bigint | FK→[DocPosStatus](#crs-docposstatus) |  |
| `pmdlMaterialCode` | varchar(224) |  | Код материала (PMDL/ЕДИС) |
| `isPack` | boolean | NOT NULL |  |
| `label` | varchar(1024) |  |  |
| `pmdlZoneCode` | varchar(64) |  |  |
| `zoneNum` | bigint |  |  |
| `zoneZ` | bigint |  |  |
| `pmdlTaraCode` | varchar(64) |  |  |
| `pmdlStandCode` | varchar(64) |  |  |
| `taraNum` | bigint |  |  |
| `qual` | varchar(128) |  |  |
| `privateChemId` | bigint | FK→[Chem](#crs-chem) |  |
| `amount` | integer |  |  |
| `theorVal` | numeric |  |  |
| `factVal` | numeric |  |  |
| `packVal` | numeric |  |  |
| `unitId` | bigint | FK→[Unit](#crs-unit) |  |
| `isChange` | boolean | NOT NULL |  |
| `prUS1` | text |  |  |
| `prUS2` | text |  |  |
| `prUS3` | text |  |  |
| `prUS4` | text |  |  |
| `prUS5` | text |  |  |
| `prUS6` | text |  |  |
| `prUS7` | text |  |  |
| `prUS8` | text |  |  |
| `prUS9` | text |  |  |
| `prUS10` | text |  |  |
| `prUS11` | text |  |  |
| `prUS12` | text |  |  |
| `prUS13` | text |  |  |
| `prUS14` | text |  |  |
| `prUS15` | text |  |  |
| `prUS16` | text |  |  |
| `prUS17` | text |  |  |
| `prUS18` | text |  |  |
| `prUS19` | text |  |  |
| `prUS20` | text |  |  |
| `prUI1` | bigint |  |  |
| `prUI2` | bigint |  |  |
| `prUI3` | bigint |  |  |
| `prUI4` | bigint |  |  |
| `prUI5` | bigint |  |  |
| `prUI6` | bigint |  |  |
| `prUI7` | bigint |  |  |
| `prUI8` | bigint |  |  |
| `prUI9` | bigint |  |  |
| `prUI10` | bigint |  |  |
| `prUI11` | bigint |  |  |
| `prUI12` | bigint |  |  |
| `prUI13` | bigint |  |  |
| `prUI14` | bigint |  |  |
| `prUI15` | bigint |  |  |
| `prUI16` | bigint |  |  |
| `prUI17` | bigint |  |  |
| `prUI18` | bigint |  |  |
| `prUI19` | bigint |  |  |
| `prUI20` | bigint |  |  |
| `prUF1` | numeric(18,6) |  |  |
| `prUF2` | numeric(18,6) |  |  |
| `prUF3` | numeric(18,6) |  |  |
| `prUF4` | numeric(18,6) |  |  |
| `prUF5` | numeric(18,6) |  |  |
| `prUF6` | numeric(18,6) |  |  |
| `prUF7` | numeric(18,6) |  |  |
| `prUF8` | numeric(18,6) |  |  |
| `prUF9` | numeric(18,6) |  |  |
| `prUF10` | numeric(18,6) |  |  |
| `prUF11` | numeric(18,6) |  |  |
| `prUF12` | numeric(18,6) |  |  |
| `prUF13` | numeric(18,6) |  |  |
| `prUF14` | numeric(18,6) |  |  |
| `prUF15` | numeric(18,6) |  |  |
| `prUF16` | numeric(18,6) |  |  |
| `prUF17` | numeric(18,6) |  |  |
| `prUF18` | numeric(18,6) |  |  |
| `prUF19` | numeric(18,6) |  |  |
| `prUF20` | numeric(18,6) |  |  |
| `prUT1` | timestamptz |  |  |
| `prUT2` | timestamptz |  |  |
| `prUT3` | timestamptz |  |  |
| `prUT4` | timestamptz |  |  |
| `prUT5` | timestamptz |  |  |
| `prUT6` | timestamptz |  |  |
| `prUT7` | timestamptz |  |  |
| `prUT8` | timestamptz |  |  |
| `prUT9` | timestamptz |  |  |
| `prUT10` | timestamptz |  |  |
| `prUT11` | timestamptz |  |  |
| `prUT12` | timestamptz |  |  |
| `prUT13` | timestamptz |  |  |
| `prUT14` | timestamptz |  |  |
| `prUT15` | timestamptz |  |  |
| `prUT16` | timestamptz |  |  |
| `prUT17` | timestamptz |  |  |
| `prUT18` | timestamptz |  |  |
| `prUT19` | timestamptz |  |  |
| `prUT20` | timestamptz |  |  |
| `prUD1` | date |  |  |
| `prUD2` | date |  |  |
| `prUD3` | date |  |  |
| `prUD4` | date |  |  |
| `prUD5` | date |  |  |
| `prUD6` | date |  |  |
| `prUD7` | date |  |  |
| `prUD8` | date |  |  |
| `prUD9` | date |  |  |
| `prUD10` | date |  |  |
| `prUD11` | date |  |  |
| `prUD12` | date |  |  |
| `prUD13` | date |  |  |
| `prUD14` | date |  |  |
| `prUD15` | date |  |  |
| `prUD16` | date |  |  |
| `prUD17` | date |  |  |
| `prUD18` | date |  |  |
| `prUD19` | date |  |  |
| `prUD20` | date |  |  |
| `prUB1` | boolean |  |  |
| `prUB2` | boolean |  |  |
| `prUB3` | boolean |  |  |
| `prUB4` | boolean |  |  |
| `prUB5` | boolean |  |  |
| `prUB6` | boolean |  |  |
| `prUB7` | boolean |  |  |
| `prUB8` | boolean |  |  |
| `prUB9` | boolean |  |  |
| `prUB10` | boolean |  |  |
| `prUB11` | boolean |  |  |
| `prUB12` | boolean |  |  |
| `prUB13` | boolean |  |  |
| `prUB14` | boolean |  |  |
| `prUB15` | boolean |  |  |
| `prUB16` | boolean |  |  |
| `prUB17` | boolean |  |  |
| `prUB18` | boolean |  |  |
| `prUB19` | boolean |  |  |
| `prUB20` | boolean |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>DocPosUnitAttr</b></code> — Атрибут ЕДИ позиции <sub>(16 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `docPosUnitId` | bigint | FK→[DocPosUnit](#crs-docposunit) NOT NULL |  |
| `pmdlGlobalAttrCode` | varchar(64) | NOT NULL |  |
| `pmdlLocalAttrCode` | varchar(353) | NOT NULL |  |
| `isChange` | boolean | NOT NULL |  |
| `prName` | varchar(64) |  |  |
| `valS` | text |  |  |
| `valI` | bigint |  |  |
| `valF` | numeric(18,6) |  |  |
| `valT` | timestamptz |  |  |
| `valD` | date |  |  |
| `valB` | boolean |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>DocPosWork</b></code> — Работы по позиции документа <sub>(18 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `docPosId` | bigint | FK→[DocPos](#crs-docpos) NOT NULL |  |
| `pmdlDocWorkCode` | varchar(128) | NOT NULL |  |
| `seqNum` | integer | NOT NULL | Порядковый номер |
| `state` | varchar(32) | NOT NULL | Состояние |
| `desc` | varchar(1024) |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `workFinish` | timestamptz |  |  |
| `workFinishCrew` | varchar(10) |  |  |
| `workFinishProdDate` | date |  |  |
| `workFinishShift` | integer |  |  |
| `workStart` | timestamptz |  |  |
| `workStartCrew` | varchar(10) |  |  |
| `workStartProdDate` | date |  |  |
| `workStartShift` | integer |  |  |

</details>

<details><summary><code><b>LogExchangeMtsd</b></code> — Журнал обмена с МТСД (весы) <sub>(10 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `docId` | bigint | FK→[Doc](#crs-doc) NOT NULL | Идентификатор документа |
| `sendTime` | timestamptz |  |  |
| `sendFlag` | boolean | NOT NULL |  |
| `receiveTime` | timestamptz |  |  |
| `receiveFlag` | boolean | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `updatedBy` | uuid |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>PendingAssignmentRegistry</b></code> — Реестр отложенных назначений <sub>(11 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `docId` | bigint | NOT NULL | Идентификатор документа |
| `docPosId` | bigint | NOT NULL |  |
| `docPosUnitId` | bigint | NOT NULL |  |
| `docShiftId` | bigint |  |  |
| `docPosShiftId` | bigint |  |  |
| `pmdlDocShiftCode` | varchar(128) |  |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `updatedBy` | uuid |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

### Единицы хранения (ЕДИ) и материалы

<details><summary><code><b>Chem</b></code> — Химия (марка сплава) <sub>(249 атр., 7 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `pmdlMaterialChemCode` | varchar(64) | NOT NULL |  |
| `createMode` | varchar(32) | NOT NULL |  |
| `versionVal` | varchar(256) |  |  |
| `prior` | integer | NOT NULL |  |
| `prUS1` | text |  |  |
| `prUS2` | text |  |  |
| `prUS3` | text |  |  |
| `prUS4` | text |  |  |
| `prUS5` | text |  |  |
| `prUS6` | text |  |  |
| `prUS7` | text |  |  |
| `prUS8` | text |  |  |
| `prUS9` | text |  |  |
| `prUS10` | text |  |  |
| `prUS11` | text |  |  |
| `prUS12` | text |  |  |
| `prUS13` | text |  |  |
| `prUS14` | text |  |  |
| `prUS15` | text |  |  |
| `prUS16` | text |  |  |
| `prUS17` | text |  |  |
| `prUS18` | text |  |  |
| `prUS19` | text |  |  |
| `prUS20` | text |  |  |
| `prUI1` | bigint |  |  |
| `prUI2` | bigint |  |  |
| `prUI3` | bigint |  |  |
| `prUI4` | bigint |  |  |
| `prUI5` | bigint |  |  |
| `prUI6` | bigint |  |  |
| `prUI7` | bigint |  |  |
| `prUI8` | bigint |  |  |
| `prUI9` | bigint |  |  |
| `prUI10` | bigint |  |  |
| `prUI11` | bigint |  |  |
| `prUI12` | bigint |  |  |
| `prUI13` | bigint |  |  |
| `prUI14` | bigint |  |  |
| `prUI15` | bigint |  |  |
| `prUI16` | bigint |  |  |
| `prUI17` | bigint |  |  |
| `prUI18` | bigint |  |  |
| `prUI19` | bigint |  |  |
| `prUI20` | bigint |  |  |
| `prUF1` | numeric(18,6) |  |  |
| `prUF2` | numeric(18,6) |  |  |
| `prUF3` | numeric(18,6) |  |  |
| `prUF4` | numeric(18,6) |  |  |
| `prUF5` | numeric(18,6) |  |  |
| `prUF6` | numeric(18,6) |  |  |
| `prUF7` | numeric(18,6) |  |  |
| `prUF8` | numeric(18,6) |  |  |
| `prUF9` | numeric(18,6) |  |  |
| `prUF10` | numeric(18,6) |  |  |
| `prUF11` | numeric(18,6) |  |  |
| `prUF12` | numeric(18,6) |  |  |
| `prUF13` | numeric(18,6) |  |  |
| `prUF14` | numeric(18,6) |  |  |
| `prUF15` | numeric(18,6) |  |  |
| `prUF16` | numeric(18,6) |  |  |
| `prUF17` | numeric(18,6) |  |  |
| `prUF18` | numeric(18,6) |  |  |
| `prUF19` | numeric(18,6) |  |  |
| `prUF20` | numeric(18,6) |  |  |
| `prUT1` | timestamptz |  |  |
| `prUT2` | timestamptz |  |  |
| `prUT3` | timestamptz |  |  |
| `prUT4` | timestamptz |  |  |
| `prUT5` | timestamptz |  |  |
| `prUT6` | timestamptz |  |  |
| `prUT7` | timestamptz |  |  |
| `prUT8` | timestamptz |  |  |
| `prUT9` | timestamptz |  |  |
| `prUT10` | timestamptz |  |  |
| `prUT11` | timestamptz |  |  |
| `prUT12` | timestamptz |  |  |
| `prUT13` | timestamptz |  |  |
| `prUT14` | timestamptz |  |  |
| `prUT15` | timestamptz |  |  |
| `prUT16` | timestamptz |  |  |
| `prUT17` | timestamptz |  |  |
| `prUT18` | timestamptz |  |  |
| `prUT19` | timestamptz |  |  |
| `prUT20` | timestamptz |  |  |
| `prUD1` | date |  |  |
| `prUD2` | date |  |  |
| `prUD3` | date |  |  |
| `prUD4` | date |  |  |
| `prUD5` | date |  |  |
| `prUD6` | date |  |  |
| `prUD7` | date |  |  |
| `prUD8` | date |  |  |
| `prUD9` | date |  |  |
| `prUD10` | date |  |  |
| `prUD11` | date |  |  |
| `prUD12` | date |  |  |
| `prUD13` | date |  |  |
| `prUD14` | date |  |  |
| `prUD15` | date |  |  |
| `prUD16` | date |  |  |
| `prUD17` | date |  |  |
| `prUD18` | date |  |  |
| `prUD19` | date |  |  |
| `prUD20` | date |  |  |
| `prUB1` | boolean |  |  |
| `prUB2` | boolean |  |  |
| `prUB3` | boolean |  |  |
| `prUB4` | boolean |  |  |
| `prUB5` | boolean |  |  |
| `prUB6` | boolean |  |  |
| `prUB7` | boolean |  |  |
| `prUB8` | boolean |  |  |
| `prUB9` | boolean |  |  |
| `prUB10` | boolean |  |  |
| `prUB11` | boolean |  |  |
| `prUB12` | boolean |  |  |
| `prUB13` | boolean |  |  |
| `prUB14` | boolean |  |  |
| `prUB15` | boolean |  |  |
| `prUB16` | boolean |  |  |
| `prUB17` | boolean |  |  |
| `prUB18` | boolean |  |  |
| `prUB19` | boolean |  |  |
| `prUB20` | boolean |  |  |
| `prChemS1` | text |  |  |
| `prChemS2` | text |  |  |
| `prChemS3` | text |  |  |
| `prChemS4` | text |  |  |
| `prChemS5` | text |  |  |
| `prChemS6` | text |  |  |
| `prChemS7` | text |  |  |
| `prChemS8` | text |  |  |
| `prChemS9` | text |  |  |
| `prChemS10` | text |  |  |
| `prChemS11` | text |  |  |
| `prChemS12` | text |  |  |
| `prChemS13` | text |  |  |
| `prChemS14` | text |  |  |
| `prChemS15` | text |  |  |
| `prChemS16` | text |  |  |
| `prChemS17` | text |  |  |
| `prChemS18` | text |  |  |
| `prChemS19` | text |  |  |
| `prChemS20` | text |  |  |
| `prChemI1` | bigint |  |  |
| `prChemI2` | bigint |  |  |
| `prChemI3` | bigint |  |  |
| `prChemI4` | bigint |  |  |
| `prChemI5` | bigint |  |  |
| `prChemI6` | bigint |  |  |
| `prChemI7` | bigint |  |  |
| `prChemI8` | bigint |  |  |
| `prChemI9` | bigint |  |  |
| `prChemI10` | bigint |  |  |
| `prChemI11` | bigint |  |  |
| `prChemI12` | bigint |  |  |
| `prChemI13` | bigint |  |  |
| `prChemI14` | bigint |  |  |
| `prChemI15` | bigint |  |  |
| `prChemI16` | bigint |  |  |
| `prChemI17` | bigint |  |  |
| `prChemI18` | bigint |  |  |
| `prChemI19` | bigint |  |  |
| `prChemI20` | bigint |  |  |
| `prChemF1` | numeric(18,6) |  |  |
| `prChemF2` | numeric(18,6) |  |  |
| `prChemF3` | numeric(18,6) |  |  |
| `prChemF4` | numeric(18,6) |  |  |
| `prChemF5` | numeric(18,6) |  |  |
| `prChemF6` | numeric(18,6) |  |  |
| `prChemF7` | numeric(18,6) |  |  |
| `prChemF8` | numeric(18,6) |  |  |
| `prChemF9` | numeric(18,6) |  |  |
| `prChemF10` | numeric(18,6) |  |  |
| `prChemF11` | numeric(18,6) |  |  |
| `prChemF12` | numeric(18,6) |  |  |
| `prChemF13` | numeric(18,6) |  |  |
| `prChemF14` | numeric(18,6) |  |  |
| `prChemF15` | numeric(18,6) |  |  |
| `prChemF16` | numeric(18,6) |  |  |
| `prChemF17` | numeric(18,6) |  |  |
| `prChemF18` | numeric(18,6) |  |  |
| `prChemF19` | numeric(18,6) |  |  |
| `prChemF20` | numeric(18,6) |  |  |
| `prChemT1` | timestamptz |  |  |
| `prChemT2` | timestamptz |  |  |
| `prChemT3` | timestamptz |  |  |
| `prChemT4` | timestamptz |  |  |
| `prChemT5` | timestamptz |  |  |
| `prChemT6` | timestamptz |  |  |
| `prChemT7` | timestamptz |  |  |
| `prChemT8` | timestamptz |  |  |
| `prChemT9` | timestamptz |  |  |
| `prChemT10` | timestamptz |  |  |
| `prChemT11` | timestamptz |  |  |
| `prChemT12` | timestamptz |  |  |
| `prChemT13` | timestamptz |  |  |
| `prChemT14` | timestamptz |  |  |
| `prChemT15` | timestamptz |  |  |
| `prChemT16` | timestamptz |  |  |
| `prChemT17` | timestamptz |  |  |
| `prChemT18` | timestamptz |  |  |
| `prChemT19` | timestamptz |  |  |
| `prChemT20` | timestamptz |  |  |
| `prChemD1` | date |  |  |
| `prChemD2` | date |  |  |
| `prChemD3` | date |  |  |
| `prChemD4` | date |  |  |
| `prChemD5` | date |  |  |
| `prChemD6` | date |  |  |
| `prChemD7` | date |  |  |
| `prChemD8` | date |  |  |
| `prChemD9` | date |  |  |
| `prChemD10` | date |  |  |
| `prChemD11` | date |  |  |
| `prChemD12` | date |  |  |
| `prChemD13` | date |  |  |
| `prChemD14` | date |  |  |
| `prChemD15` | date |  |  |
| `prChemD16` | date |  |  |
| `prChemD17` | date |  |  |
| `prChemD18` | date |  |  |
| `prChemD19` | date |  |  |
| `prChemD20` | date |  |  |
| `prChemB1` | boolean |  |  |
| `prChemB2` | boolean |  |  |
| `prChemB3` | boolean |  |  |
| `prChemB4` | boolean |  |  |
| `prChemB5` | boolean |  |  |
| `prChemB6` | boolean |  |  |
| `prChemB7` | boolean |  |  |
| `prChemB8` | boolean |  |  |
| `prChemB9` | boolean |  |  |
| `prChemB10` | boolean |  |  |
| `prChemB11` | boolean |  |  |
| `prChemB12` | boolean |  |  |
| `prChemB13` | boolean |  |  |
| `prChemB14` | boolean |  |  |
| `prChemB15` | boolean |  |  |
| `prChemB16` | boolean |  |  |
| `prChemB17` | boolean |  |  |
| `prChemB18` | boolean |  |  |
| `prChemB19` | boolean |  |  |
| `prChemB20` | boolean |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>ChemAttr</b></code> — Атрибут химии <sub>(16 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `chemId` | bigint | FK→[Chem](#crs-chem) NOT NULL |  |
| `pmdlGlobalAttrCode` | varchar(64) | NOT NULL |  |
| `pmdlLocalAttrCode` | varchar(353) | NOT NULL |  |
| `prName` | varchar(64) | NOT NULL |  |
| `valS` | text |  |  |
| `valI` | bigint |  |  |
| `valF` | numeric(18,6) |  |  |
| `valT` | timestamptz |  |  |
| `valD` | date |  |  |
| `valB` | boolean |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `isMatCreate` | boolean | NOT NULL |  |

</details>

<details><summary><code><b>ChemToUnit</b></code> — Привязка химии к ЕДИ <sub>(9 атр., 3 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `storeId` | bigint | FK→[Store](#crs-store) NOT NULL |  |
| `chemId` | bigint | FK→[Chem](#crs-chem) NOT NULL |  |
| `isMain` | boolean | NOT NULL |  |
| `unitId` | bigint | FK→[Unit](#crs-unit) NOT NULL |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>ChemVal</b></code> — Значение элемента химии <sub>(15 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `chemId` | bigint | FK→[Chem](#crs-chem) NOT NULL |  |
| `pmdlGlobalAttrCode` | varchar(64) | NOT NULL |  |
| `pmdlLocalAttrCode` | varchar(353) | NOT NULL |  |
| `prName` | varchar(64) |  |  |
| `valS` | text |  |  |
| `valI` | bigint |  |  |
| `valF` | numeric(18,6) |  |  |
| `valT` | timestamptz |  |  |
| `valD` | date |  |  |
| `valB` | boolean |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>Dop</b></code> — Доп (дополнительный признак ТМЦ) <sub>(248 атр., 4 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `pmdlMaterialPropCode` | varchar(64) | NOT NULL |  |
| `versionVal` | varchar(256) |  |  |
| `prior` | integer | NOT NULL |  |
| `prUS1` | text |  |  |
| `prUS2` | text |  |  |
| `prUS3` | text |  |  |
| `prUS4` | text |  |  |
| `prUS5` | text |  |  |
| `prUS6` | text |  |  |
| `prUS7` | text |  |  |
| `prUS8` | text |  |  |
| `prUS9` | text |  |  |
| `prUS10` | text |  |  |
| `prUS11` | text |  |  |
| `prUS12` | text |  |  |
| `prUS13` | text |  |  |
| `prUS14` | text |  |  |
| `prUS15` | text |  |  |
| `prUS16` | text |  |  |
| `prUS17` | text |  |  |
| `prUS18` | text |  |  |
| `prUS19` | text |  |  |
| `prUS20` | text |  |  |
| `prUI1` | bigint |  |  |
| `prUI2` | bigint |  |  |
| `prUI3` | bigint |  |  |
| `prUI4` | bigint |  |  |
| `prUI5` | bigint |  |  |
| `prUI6` | bigint |  |  |
| `prUI7` | bigint |  |  |
| `prUI8` | bigint |  |  |
| `prUI9` | bigint |  |  |
| `prUI10` | bigint |  |  |
| `prUI11` | bigint |  |  |
| `prUI12` | bigint |  |  |
| `prUI13` | bigint |  |  |
| `prUI14` | bigint |  |  |
| `prUI15` | bigint |  |  |
| `prUI16` | bigint |  |  |
| `prUI17` | bigint |  |  |
| `prUI18` | bigint |  |  |
| `prUI19` | bigint |  |  |
| `prUI20` | bigint |  |  |
| `prUF1` | numeric(18,6) |  |  |
| `prUF2` | numeric(18,6) |  |  |
| `prUF3` | numeric(18,6) |  |  |
| `prUF4` | numeric(18,6) |  |  |
| `prUF5` | numeric(18,6) |  |  |
| `prUF6` | numeric(18,6) |  |  |
| `prUF7` | numeric(18,6) |  |  |
| `prUF8` | numeric(18,6) |  |  |
| `prUF9` | numeric(18,6) |  |  |
| `prUF10` | numeric(18,6) |  |  |
| `prUF11` | numeric(18,6) |  |  |
| `prUF12` | numeric(18,6) |  |  |
| `prUF13` | numeric(18,6) |  |  |
| `prUF14` | numeric(18,6) |  |  |
| `prUF15` | numeric(18,6) |  |  |
| `prUF16` | numeric(18,6) |  |  |
| `prUF17` | numeric(18,6) |  |  |
| `prUF18` | numeric(18,6) |  |  |
| `prUF19` | numeric(18,6) |  |  |
| `prUF20` | numeric(18,6) |  |  |
| `prUT1` | timestamptz |  |  |
| `prUT2` | timestamptz |  |  |
| `prUT3` | timestamptz |  |  |
| `prUT4` | timestamptz |  |  |
| `prUT5` | timestamptz |  |  |
| `prUT6` | timestamptz |  |  |
| `prUT7` | timestamptz |  |  |
| `prUT8` | timestamptz |  |  |
| `prUT9` | timestamptz |  |  |
| `prUT10` | timestamptz |  |  |
| `prUT11` | timestamptz |  |  |
| `prUT12` | timestamptz |  |  |
| `prUT13` | timestamptz |  |  |
| `prUT14` | timestamptz |  |  |
| `prUT15` | timestamptz |  |  |
| `prUT16` | timestamptz |  |  |
| `prUT17` | timestamptz |  |  |
| `prUT18` | timestamptz |  |  |
| `prUT19` | timestamptz |  |  |
| `prUT20` | timestamptz |  |  |
| `prUD1` | date |  |  |
| `prUD2` | date |  |  |
| `prUD3` | date |  |  |
| `prUD4` | date |  |  |
| `prUD5` | date |  |  |
| `prUD6` | date |  |  |
| `prUD7` | date |  |  |
| `prUD8` | date |  |  |
| `prUD9` | date |  |  |
| `prUD10` | date |  |  |
| `prUD11` | date |  |  |
| `prUD12` | date |  |  |
| `prUD13` | date |  |  |
| `prUD14` | date |  |  |
| `prUD15` | date |  |  |
| `prUD16` | date |  |  |
| `prUD17` | date |  |  |
| `prUD18` | date |  |  |
| `prUD19` | date |  |  |
| `prUD20` | date |  |  |
| `prUB1` | boolean |  |  |
| `prUB2` | boolean |  |  |
| `prUB3` | boolean |  |  |
| `prUB4` | boolean |  |  |
| `prUB5` | boolean |  |  |
| `prUB6` | boolean |  |  |
| `prUB7` | boolean |  |  |
| `prUB8` | boolean |  |  |
| `prUB9` | boolean |  |  |
| `prUB10` | boolean |  |  |
| `prUB11` | boolean |  |  |
| `prUB12` | boolean |  |  |
| `prUB13` | boolean |  |  |
| `prUB14` | boolean |  |  |
| `prUB15` | boolean |  |  |
| `prUB16` | boolean |  |  |
| `prUB17` | boolean |  |  |
| `prUB18` | boolean |  |  |
| `prUB19` | boolean |  |  |
| `prUB20` | boolean |  |  |
| `prDopS1` | text |  |  |
| `prDopS2` | text |  |  |
| `prDopS3` | text |  |  |
| `prDopS4` | text |  |  |
| `prDopS5` | text |  |  |
| `prDopS6` | text |  |  |
| `prDopS7` | text |  |  |
| `prDopS8` | text |  |  |
| `prDopS9` | text |  |  |
| `prDopS10` | text |  |  |
| `prDopS11` | text |  |  |
| `prDopS12` | text |  |  |
| `prDopS13` | text |  |  |
| `prDopS14` | text |  |  |
| `prDopS15` | text |  |  |
| `prDopS16` | text |  |  |
| `prDopS17` | text |  |  |
| `prDopS18` | text |  |  |
| `prDopS19` | text |  |  |
| `prDopS20` | text |  |  |
| `prDopI1` | bigint |  |  |
| `prDopI2` | bigint |  |  |
| `prDopI3` | bigint |  |  |
| `prDopI4` | bigint |  |  |
| `prDopI5` | bigint |  |  |
| `prDopI6` | bigint |  |  |
| `prDopI7` | bigint |  |  |
| `prDopI8` | bigint |  |  |
| `prDopI9` | bigint |  |  |
| `prDopI10` | bigint |  |  |
| `prDopI11` | bigint |  |  |
| `prDopI12` | bigint |  |  |
| `prDopI13` | bigint |  |  |
| `prDopI14` | bigint |  |  |
| `prDopI15` | bigint |  |  |
| `prDopI16` | bigint |  |  |
| `prDopI17` | bigint |  |  |
| `prDopI18` | bigint |  |  |
| `prDopI19` | bigint |  |  |
| `prDopI20` | bigint |  |  |
| `prDopF1` | numeric(18,6) |  |  |
| `prDopF2` | numeric(18,6) |  |  |
| `prDopF3` | numeric(18,6) |  |  |
| `prDopF4` | numeric(18,6) |  |  |
| `prDopF5` | numeric(18,6) |  |  |
| `prDopF6` | numeric(18,6) |  |  |
| `prDopF7` | numeric(18,6) |  |  |
| `prDopF8` | numeric(18,6) |  |  |
| `prDopF9` | numeric(18,6) |  |  |
| `prDopF10` | numeric(18,6) |  |  |
| `prDopF11` | numeric(18,6) |  |  |
| `prDopF12` | numeric(18,6) |  |  |
| `prDopF13` | numeric(18,6) |  |  |
| `prDopF14` | numeric(18,6) |  |  |
| `prDopF15` | numeric(18,6) |  |  |
| `prDopF16` | numeric(18,6) |  |  |
| `prDopF17` | numeric(18,6) |  |  |
| `prDopF18` | numeric(18,6) |  |  |
| `prDopF19` | numeric(18,6) |  |  |
| `prDopF20` | numeric(18,6) |  |  |
| `prDopT1` | timestamptz |  |  |
| `prDopT2` | timestamptz |  |  |
| `prDopT3` | timestamptz |  |  |
| `prDopT4` | timestamptz |  |  |
| `prDopT5` | timestamptz |  |  |
| `prDopT6` | timestamptz |  |  |
| `prDopT7` | timestamptz |  |  |
| `prDopT8` | timestamptz |  |  |
| `prDopT9` | timestamptz |  |  |
| `prDopT10` | timestamptz |  |  |
| `prDopT11` | timestamptz |  |  |
| `prDopT12` | timestamptz |  |  |
| `prDopT13` | timestamptz |  |  |
| `prDopT14` | timestamptz |  |  |
| `prDopT15` | timestamptz |  |  |
| `prDopT16` | timestamptz |  |  |
| `prDopT17` | timestamptz |  |  |
| `prDopT18` | timestamptz |  |  |
| `prDopT19` | timestamptz |  |  |
| `prDopT20` | timestamptz |  |  |
| `prDopD1` | date |  |  |
| `prDopD2` | date |  |  |
| `prDopD3` | date |  |  |
| `prDopD4` | date |  |  |
| `prDopD5` | date |  |  |
| `prDopD6` | date |  |  |
| `prDopD7` | date |  |  |
| `prDopD8` | date |  |  |
| `prDopD9` | date |  |  |
| `prDopD10` | date |  |  |
| `prDopD11` | date |  |  |
| `prDopD12` | date |  |  |
| `prDopD13` | date |  |  |
| `prDopD14` | date |  |  |
| `prDopD15` | date |  |  |
| `prDopD16` | date |  |  |
| `prDopD17` | date |  |  |
| `prDopD18` | date |  |  |
| `prDopD19` | date |  |  |
| `prDopD20` | date |  |  |
| `prDopB1` | boolean |  |  |
| `prDopB2` | boolean |  |  |
| `prDopB3` | boolean |  |  |
| `prDopB4` | boolean |  |  |
| `prDopB5` | boolean |  |  |
| `prDopB6` | boolean |  |  |
| `prDopB7` | boolean |  |  |
| `prDopB8` | boolean |  |  |
| `prDopB9` | boolean |  |  |
| `prDopB10` | boolean |  |  |
| `prDopB11` | boolean |  |  |
| `prDopB12` | boolean |  |  |
| `prDopB13` | boolean |  |  |
| `prDopB14` | boolean |  |  |
| `prDopB15` | boolean |  |  |
| `prDopB16` | boolean |  |  |
| `prDopB17` | boolean |  |  |
| `prDopB18` | boolean |  |  |
| `prDopB19` | boolean |  |  |
| `prDopB20` | boolean |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>DopAttr</b></code> — Атрибут допа <sub>(16 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `dopId` | bigint | FK→[Dop](#crs-dop) NOT NULL |  |
| `pmdlGlobalAttrCode` | varchar(64) | NOT NULL |  |
| `pmdlLocalAttrCode` | varchar(353) | NOT NULL |  |
| `prName` | varchar(64) | NOT NULL |  |
| `valS` | text |  |  |
| `valI` | bigint |  |  |
| `valF` | numeric(18,6) |  |  |
| `valT` | timestamptz |  |  |
| `valD` | date |  |  |
| `valB` | boolean |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `isMatCreate` | boolean | NOT NULL |  |

</details>

<details><summary><code><b>DopToUnit</b></code> — Привязка допа к ЕДИ <sub>(9 атр., 3 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `storeId` | bigint | FK→[Store](#crs-store) NOT NULL |  |
| `dopId` | bigint | FK→[Dop](#crs-dop) NOT NULL |  |
| `isMain` | boolean | NOT NULL |  |
| `unitId` | bigint | FK→[Unit](#crs-unit) NOT NULL |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>DopVal</b></code> — Значение допа <sub>(15 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `dopId` | bigint | FK→[Dop](#crs-dop) NOT NULL |  |
| `pmdlGlobalAttrCode` | varchar(64) | NOT NULL |  |
| `pmdlLocalAttrCode` | varchar(353) | NOT NULL |  |
| `prName` | varchar(64) |  |  |
| `valS` | text |  |  |
| `valI` | bigint |  |  |
| `valF` | numeric(18,6) |  |  |
| `valT` | timestamptz |  |  |
| `valD` | date |  |  |
| `valB` | boolean |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>Energy</b></code> — Потребление энергии <sub>(7 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `equipmentCode` | varchar(64) | NOT NULL | Код оборудования/агрегата |
| `operId` | bigint | FK→[Oper](#crs-oper) |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>EnergyPosition</b></code> — Позиция потребления энергии <sub>(10 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `energyId` | bigint | FK→[Energy](#crs-energy) NOT NULL |  |
| `refResourceCode` | varchar(64) | NOT NULL |  |
| `value` | numeric(18,6) | NOT NULL |  |
| `dateMin` | timestamptz | NOT NULL |  |
| `dateMax` | timestamptz | NOT NULL |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>HistoryWeighting</b></code> — История взвешиваний ЕДИ <sub>(10 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `unitId` | bigint | FK→[Unit](#crs-unit) NOT NULL |  |
| `dataWeight` | timestamptz | NOT NULL |  |
| `wasteWeight` | numeric(18,3) | NOT NULL |  |
| `typeWeighing` | varchar(32) | NOT NULL |  |
| `wasteWeightPrev` | numeric(18,3) |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>Material</b></code> — Материал / номенклатура (справ.) <sub>(31 атр., 5 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `code` | varchar(64) | **PK** NOT NULL |  |
| `exCode` | varchar(256) |  |  |
| `name` | varchar(256) | NOT NULL |  |
| `description` | text |  |  |
| `uom` | varchar(64) | NOT NULL |  |
| `type` | varchar(32) | NOT NULL | Тип |
| `classCode` | varchar(64) |  |  |
| `picture` | varchar(256) |  |  |
| `constCount` | boolean | NOT NULL |  |
| `isNotNullWeightCalc` | boolean | NOT NULL |  |
| `isNotNullWeightFact` | boolean | NOT NULL |  |
| `weightCalcMode` | varchar(32) |  |  |
| `calcFormulaCode` | varchar(64) |  |  |
| `calcFormulaAttr` | text |  |  |
| `calcConst` | numeric(12,3) |  |  |
| `deviationWeightFactMin` | numeric(12,3) |  |  |
| `deviationWeightFactMax` | numeric(12,3) |  |  |
| `isWithNegative` | boolean | NOT NULL |  |
| `isHeapStore` | boolean | NOT NULL |  |
| `isWithTara` | boolean | NOT NULL |  |
| `isOnlyStore` | boolean | NOT NULL |  |
| `chemCode` | varchar(64) |  |  |
| `propCode` | varchar(64) |  |  |
| `isPack` | boolean | NOT NULL |  |
| `isWithPack` | boolean | NOT NULL |  |
| `isDeleted` | boolean | NOT NULL |  |
| `state` | varchar(32) | NOT NULL | Состояние |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>PtcProduction</b></code> — Данные ПТС производства <sub>(11 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `pdiId` | bigint | FK→[Pdi](#crs-pdi) NOT NULL |  |
| `charId` | bigint | NOT NULL |  |
| `valueMin` | varchar(128) |  |  |
| `valueTarget` | varchar(128) |  |  |
| `valueMax` | varchar(128) |  |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `updatedBy` | uuid |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `charNum` | bigint |  |  |

</details>

<details><summary><code><b>Quantity</b></code> — Количество ЕДИ (движение) <sub>(23 атр., 7 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `unitId` | bigint | FK→[Unit](#crs-unit) NOT NULL |  |
| `operUnitId` | bigint | FK→[OperUnit](#crs-operunit) NOT NULL |  |
| `operSeqId` | bigint | FK→[OperSeq](#crs-operseq) |  |
| `operId` | bigint | FK→[Oper](#crs-oper) |  |
| `dateSt` | timestamptz | NOT NULL |  |
| `dateFn` | timestamptz |  |  |
| `opAmount` | integer |  |  |
| `amount` | integer |  |  |
| `difAmount` | integer |  |  |
| `opFactVal` | numeric(18,6) |  |  |
| `factVal` | numeric(18,6) |  |  |
| `theorVal` | numeric(18,6) |  |  |
| `difVal` | numeric(18,6) |  |  |
| `opPackVal` | numeric(18,6) |  |  |
| `packVal` | numeric(18,6) |  |  |
| `isFix` | boolean |  |  |
| `privateChemId` | bigint | FK→[Chem](#crs-chem) |  |
| `isFixPrivateChem` | boolean |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>ReturnedWaste</b></code> — Возвратные отходы <sub>(11 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `unitId` | bigint | FK→[Unit](#crs-unit) NOT NULL |  |
| `calcFactVal` | numeric(18,3) | NOT NULL |  |
| `factVal` | numeric(18,3) | NOT NULL |  |
| `productionStageGuid` | uuid | NOT NULL |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `dateDistribution` | timestamptz | NOT NULL |  |
| `productionStageNum` | varchar(20) | NOT NULL |  |

</details>

<details><summary><code><b>ScaleResult</b></code> — Результат весовой (весы/рулон) <sub>(10 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `dateTimeWeighting` | timestamptz | NOT NULL |  |
| `craneNum` | varchar(64) | NOT NULL |  |
| `coilNumber` | varchar(64) |  |  |
| `grossWeight` | numeric(18,3) | NOT NULL | Вес брутто |
| `isLinked` | boolean | NOT NULL |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>Store</b></code> — Ячейка хранения ЕДИ (склад) <sub>(151 атр., 30 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `unitId` | bigint | FK→[Unit](#crs-unit) NOT NULL |  |
| `operUnitId` | bigint | FK→[OperUnit](#crs-operunit) NOT NULL |  |
| `operSeqId` | bigint | FK→[OperSeq](#crs-operseq) NOT NULL |  |
| `operId` | bigint | FK→[Oper](#crs-oper) NOT NULL |  |
| `docPosStatusId` | bigint | FK→[DocPosStatus](#crs-docposstatus) |  |
| `isActive` | boolean | NOT NULL |  |
| `dateSt` | timestamptz | NOT NULL |  |
| `dateFn` | timestamptz |  |  |
| `pmdlZoneCode` | varchar(64) | NOT NULL |  |
| `zoneNum` | bigint | NOT NULL |  |
| `zoneZ` | bigint | NOT NULL |  |
| `inheritZoneId` | bigint | FK→[Store](#crs-store) |  |
| `pmdlStandCode` | varchar(64) |  |  |
| `inheritStandId` | bigint | FK→[Store](#crs-store) |  |
| `pmdlTaraCode` | varchar(64) |  |  |
| `taraNum` | bigint |  |  |
| `inheritTaraId` | bigint | FK→[Store](#crs-store) |  |
| `qual` | varchar(128) |  |  |
| `inheritQualId` | bigint | FK→[Store](#crs-store) |  |
| `mainChemId` | bigint | FK→[Chem](#crs-chem) |  |
| `mainDopId` | bigint | FK→[Dop](#crs-dop) |  |
| `prUS1` | text |  |  |
| `prUS2` | text |  |  |
| `prUS3` | text |  |  |
| `prUS4` | text |  |  |
| `prUS5` | text |  |  |
| `prUS6` | text |  |  |
| `prUS7` | text |  |  |
| `prUS8` | text |  |  |
| `prUS9` | text |  |  |
| `prUS10` | text |  |  |
| `prUS11` | text |  |  |
| `prUS12` | text |  |  |
| `prUS13` | text |  |  |
| `prUS14` | text |  |  |
| `prUS15` | text |  |  |
| `prUS16` | text |  |  |
| `prUS17` | text |  |  |
| `prUS18` | text |  |  |
| `prUS19` | text |  |  |
| `prUS20` | text |  |  |
| `prUI1` | bigint |  |  |
| `prUI2` | bigint |  |  |
| `prUI3` | bigint |  |  |
| `prUI4` | bigint |  |  |
| `prUI5` | bigint |  |  |
| `prUI6` | bigint |  |  |
| `prUI7` | bigint |  |  |
| `prUI8` | bigint |  |  |
| `prUI9` | bigint |  |  |
| `prUI10` | bigint |  |  |
| `prUI11` | bigint |  |  |
| `prUI12` | bigint |  |  |
| `prUI13` | bigint |  |  |
| `prUI14` | bigint |  |  |
| `prUI15` | bigint |  |  |
| `prUI16` | bigint |  |  |
| `prUI17` | bigint |  |  |
| `prUI18` | bigint |  |  |
| `prUI19` | bigint |  |  |
| `prUI20` | bigint |  |  |
| `prUF1` | numeric(18,6) |  |  |
| `prUF2` | numeric(18,6) |  |  |
| `prUF3` | numeric(18,6) |  |  |
| `prUF4` | numeric(18,6) |  |  |
| `prUF5` | numeric(18,6) |  |  |
| `prUF6` | numeric(18,6) |  |  |
| `prUF7` | numeric(18,6) |  |  |
| `prUF8` | numeric(18,6) |  |  |
| `prUF9` | numeric(18,6) |  |  |
| `prUF10` | numeric(18,6) |  |  |
| `prUF11` | numeric(18,6) |  |  |
| `prUF12` | numeric(18,6) |  |  |
| `prUF13` | numeric(18,6) |  |  |
| `prUF14` | numeric(18,6) |  |  |
| `prUF15` | numeric(18,6) |  |  |
| `prUF16` | numeric(18,6) |  |  |
| `prUF17` | numeric(18,6) |  |  |
| `prUF18` | numeric(18,6) |  |  |
| `prUF19` | numeric(18,6) |  |  |
| `prUF20` | numeric(18,6) |  |  |
| `prUT1` | timestamptz |  |  |
| `prUT2` | timestamptz |  |  |
| `prUT3` | timestamptz |  |  |
| `prUT4` | timestamptz |  |  |
| `prUT5` | timestamptz |  |  |
| `prUT6` | timestamptz |  |  |
| `prUT7` | timestamptz |  |  |
| `prUT8` | timestamptz |  |  |
| `prUT9` | timestamptz |  |  |
| `prUT10` | timestamptz |  |  |
| `prUT11` | timestamptz |  |  |
| `prUT12` | timestamptz |  |  |
| `prUT13` | timestamptz |  |  |
| `prUT14` | timestamptz |  |  |
| `prUT15` | timestamptz |  |  |
| `prUT16` | timestamptz |  |  |
| `prUT17` | timestamptz |  |  |
| `prUT18` | timestamptz |  |  |
| `prUT19` | timestamptz |  |  |
| `prUT20` | timestamptz |  |  |
| `prUD1` | date |  |  |
| `prUD2` | date |  |  |
| `prUD3` | date |  |  |
| `prUD4` | date |  |  |
| `prUD5` | date |  |  |
| `prUD6` | date |  |  |
| `prUD7` | date |  |  |
| `prUD8` | date |  |  |
| `prUD9` | date |  |  |
| `prUD10` | date |  |  |
| `prUD11` | date |  |  |
| `prUD12` | date |  |  |
| `prUD13` | date |  |  |
| `prUD14` | date |  |  |
| `prUD15` | date |  |  |
| `prUD16` | date |  |  |
| `prUD17` | date |  |  |
| `prUD18` | date |  |  |
| `prUD19` | date |  |  |
| `prUD20` | date |  |  |
| `prUB1` | boolean |  |  |
| `prUB2` | boolean |  |  |
| `prUB3` | boolean |  |  |
| `prUB4` | boolean |  |  |
| `prUB5` | boolean |  |  |
| `prUB6` | boolean |  |  |
| `prUB7` | boolean |  |  |
| `prUB8` | boolean |  |  |
| `prUB9` | boolean |  |  |
| `prUB10` | boolean |  |  |
| `prUB11` | boolean |  |  |
| `prUB12` | boolean |  |  |
| `prUB13` | boolean |  |  |
| `prUB14` | boolean |  |  |
| `prUB15` | boolean |  |  |
| `prUB16` | boolean |  |  |
| `prUB17` | boolean |  |  |
| `prUB18` | boolean |  |  |
| `prUB19` | boolean |  |  |
| `prUB20` | boolean |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `preQualId` | bigint | FK→[Store](#crs-store) |  |
| `preStandId` | bigint | FK→[Store](#crs-store) |  |
| `preTaraId` | bigint | FK→[Store](#crs-store) |  |
| `preZoneId` | bigint | FK→[Store](#crs-store) |  |
| `operRemoveId` | bigint | FK→[Oper](#crs-oper) |  |

</details>

<details><summary><code><b>StoreAttr</b></code> — Атрибут хранения <sub>(17 атр., 5 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `storeId` | bigint | FK→[Store](#crs-store) NOT NULL |  |
| `pmdlGlobalAttrCode` | varchar(64) | NOT NULL |  |
| `pmdlLocalAttrCode` | varchar(353) | NOT NULL |  |
| `prName` | varchar(64) |  |  |
| `valS` | text |  |  |
| `valI` | bigint |  |  |
| `valF` | numeric(18,6) |  |  |
| `valT` | timestamptz |  |  |
| `valD` | date |  |  |
| `valB` | boolean |  |  |
| `inheritId` | bigint | FK→[StoreAttr](#crs-storeattr) |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `preValId` | bigint | FK→[StoreAttr](#crs-storeattr) |  |

</details>

<details><summary><code><b>TareStory</b></code> — Тара: история состояний <sub>(14 атр., 3 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `pmdlTareCode` | varchar(64) | NOT NULL |  |
| `dataBegin` | timestamptz | NOT NULL |  |
| `dataEnd` | timestamptz |  |  |
| `status` | varchar(32) | NOT NULL | Статус |
| `unitId` | bigint | FK→[Unit](#crs-unit) |  |
| `pmdlZoneCode` | varchar(64) | NOT NULL |  |
| `tareStatusId` | bigint | FK→[TareStory](#crs-tarestory) |  |
| `wastePlace` | bigint |  |  |
| `tareWeight` | numeric(6,3) | NOT NULL |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>Unit</b></code> — Единица хранения (ЕДИ) — рулон/пачка/лист <sub>(138 атр., 25 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `firstStoreId` | bigint | FK→[Store](#crs-store) |  |
| `lastStoreId` | bigint | FK→[Store](#crs-store) |  |
| `lastQuantityId` | bigint | FK→[Quantity](#crs-quantity) |  |
| `operTechId` | bigint | FK→[Oper](#crs-oper) |  |
| `operPackId` | bigint | FK→[Oper](#crs-oper) |  |
| `pmdlMaterialCode` | varchar(64) |  | Код материала (PMDL/ЕДИС) |
| `index` | bigint |  |  |
| `isPack` | boolean |  |  |
| `label` | varchar(1024) | NOT NULL |  |
| `isActive` | boolean |  |  |
| `unitKey` | text |  |  |
| `prUS1` | text |  |  |
| `prUS2` | text |  |  |
| `prUS3` | text |  |  |
| `prUS4` | text |  |  |
| `prUS5` | text |  |  |
| `prUS6` | text |  |  |
| `prUS7` | text |  |  |
| `prUS8` | text |  |  |
| `prUS9` | text |  |  |
| `prUS10` | text |  |  |
| `prUS11` | text |  |  |
| `prUS12` | text |  |  |
| `prUS13` | text |  |  |
| `prUS14` | text |  |  |
| `prUS15` | text |  |  |
| `prUS16` | text |  |  |
| `prUS17` | text |  |  |
| `prUS18` | text |  |  |
| `prUS19` | text |  |  |
| `prUS20` | text |  |  |
| `prUI1` | bigint |  |  |
| `prUI2` | bigint |  |  |
| `prUI3` | bigint |  |  |
| `prUI4` | bigint |  |  |
| `prUI5` | bigint |  |  |
| `prUI6` | bigint |  |  |
| `prUI7` | bigint |  |  |
| `prUI8` | bigint |  |  |
| `prUI9` | bigint |  |  |
| `prUI10` | bigint |  |  |
| `prUI11` | bigint |  |  |
| `prUI12` | bigint |  |  |
| `prUI13` | bigint |  |  |
| `prUI14` | bigint |  |  |
| `prUI15` | bigint |  |  |
| `prUI16` | bigint |  |  |
| `prUI17` | bigint |  |  |
| `prUI18` | bigint |  |  |
| `prUI19` | bigint |  |  |
| `prUI20` | bigint |  |  |
| `prUF1` | numeric(18,6) |  |  |
| `prUF2` | numeric(18,6) |  |  |
| `prUF3` | numeric(18,6) |  |  |
| `prUF4` | numeric(18,6) |  |  |
| `prUF5` | numeric(18,6) |  |  |
| `prUF6` | numeric(18,6) |  |  |
| `prUF7` | numeric(18,6) |  |  |
| `prUF8` | numeric(18,6) |  |  |
| `prUF9` | numeric(18,6) |  |  |
| `prUF10` | numeric(18,6) |  |  |
| `prUF11` | numeric(18,6) |  |  |
| `prUF12` | numeric(18,6) |  |  |
| `prUF13` | numeric(18,6) |  |  |
| `prUF14` | numeric(18,6) |  |  |
| `prUF15` | numeric(18,6) |  |  |
| `prUF16` | numeric(18,6) |  |  |
| `prUF17` | numeric(18,6) |  |  |
| `prUF18` | numeric(18,6) |  |  |
| `prUF19` | numeric(18,6) |  |  |
| `prUF20` | numeric(18,6) |  |  |
| `prUT1` | timestamptz |  |  |
| `prUT2` | timestamptz |  |  |
| `prUT3` | timestamptz |  |  |
| `prUT4` | timestamptz |  |  |
| `prUT5` | timestamptz |  |  |
| `prUT6` | timestamptz |  |  |
| `prUT7` | timestamptz |  |  |
| `prUT8` | timestamptz |  |  |
| `prUT9` | timestamptz |  |  |
| `prUT10` | timestamptz |  |  |
| `prUT11` | timestamptz |  |  |
| `prUT12` | timestamptz |  |  |
| `prUT13` | timestamptz |  |  |
| `prUT14` | timestamptz |  |  |
| `prUT15` | timestamptz |  |  |
| `prUT16` | timestamptz |  |  |
| `prUT17` | timestamptz |  |  |
| `prUT18` | timestamptz |  |  |
| `prUT19` | timestamptz |  |  |
| `prUT20` | timestamptz |  |  |
| `prUD1` | date |  |  |
| `prUD2` | date |  |  |
| `prUD3` | date |  |  |
| `prUD4` | date |  |  |
| `prUD5` | date |  |  |
| `prUD6` | date |  |  |
| `prUD7` | date |  |  |
| `prUD8` | date |  |  |
| `prUD9` | date |  |  |
| `prUD10` | date |  |  |
| `prUD11` | date |  |  |
| `prUD12` | date |  |  |
| `prUD13` | date |  |  |
| `prUD14` | date |  |  |
| `prUD15` | date |  |  |
| `prUD16` | date |  |  |
| `prUD17` | date |  |  |
| `prUD18` | date |  |  |
| `prUD19` | date |  |  |
| `prUD20` | date |  |  |
| `prUB1` | boolean |  |  |
| `prUB2` | boolean |  |  |
| `prUB3` | boolean |  |  |
| `prUB4` | boolean |  |  |
| `prUB5` | boolean |  |  |
| `prUB6` | boolean |  |  |
| `prUB7` | boolean |  |  |
| `prUB8` | boolean |  |  |
| `prUB9` | boolean |  |  |
| `prUB10` | boolean |  |  |
| `prUB11` | boolean |  |  |
| `prUB12` | boolean |  |  |
| `prUB13` | boolean |  |  |
| `prUB14` | boolean |  |  |
| `prUB15` | boolean |  |  |
| `prUB16` | boolean |  |  |
| `prUB17` | boolean |  |  |
| `prUB18` | boolean |  |  |
| `prUB19` | boolean |  |  |
| `prUB20` | boolean |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `inheritMaterialCode` | bigint | FK→[Unit](#crs-unit) |  |
| `preMaterialCode` | bigint | FK→[Unit](#crs-unit) |  |

</details>

<details><summary><code><b>UnitAttr</b></code> — Атрибут ЕДИ <sub>(17 атр., 5 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `unitId` | bigint | FK→[Unit](#crs-unit) NOT NULL |  |
| `pmdlGlobalAttrCode` | varchar(64) | NOT NULL |  |
| `pmdlLocalAttrCode` | varchar(353) | NOT NULL |  |
| `prName` | varchar(64) |  |  |
| `valS` | text |  |  |
| `valI` | bigint |  |  |
| `valF` | numeric(18,6) |  |  |
| `valT` | timestamptz |  |  |
| `valD` | date |  |  |
| `valB` | boolean |  |  |
| `inheritId` | bigint | FK→[UnitAttr](#crs-unitattr) |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `preValId` | bigint | FK→[UnitAttr](#crs-unitattr) |  |

</details>

<details><summary><code><b>UnitBlock</b></code> — Блокировка ЕДИ <sub>(16 атр., 3 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `label` | text |  |  |
| `unitId` | bigint | FK→[Unit](#crs-unit) |  |
| `operUnitId` | bigint | FK→[OperUnit](#crs-operunit) |  |
| `docPosStatusId` | bigint | FK→[DocPosStatus](#crs-docposstatus) |  |
| `reason` | varchar(32) | NOT NULL |  |
| `scope` | varchar(32) | NOT NULL |  |
| `grantOperList` | text |  |  |
| `denyAttrList` | text |  |  |
| `dateSt` | timestamptz |  |  |
| `dateFn` | timestamptz |  |  |
| `userDesc` | text |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>UnitGenealogy</b></code> — Генеалогия ЕДИ (переделы) <sub>(11 атр., 3 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `unitId` | bigint | FK→[Unit](#crs-unit) NOT NULL |  |
| `operId` | bigint | FK→[Oper](#crs-oper) NOT NULL |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `labelIndex` | bigint |  |  |
| `operGroupUnitId` | bigint | FK→[OperGroupUnit](#crs-opergroupunit) NOT NULL |  |
| `parentLabel` | text |  |  |
| `type` | varchar(32) | NOT NULL | Тип |

</details>

<details><summary><code><b>UnitQS</b></code> — Маршрут ЕДИ по ячейкам <sub>(22 атр., 18 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `unitId` | bigint | FK→[Unit](#crs-unit) NOT NULL |  |
| `storeId` | bigint | FK→[Store](#crs-store) NOT NULL |  |
| `quantityId` | bigint | FK→[Quantity](#crs-quantity) NOT NULL |  |
| `isActive` | boolean | NOT NULL |  |
| `dateSt` | timestamptz | NOT NULL |  |
| `dateFn` | timestamptz |  |  |
| `isFirst` | boolean | NOT NULL |  |
| `isLast` | boolean | NOT NULL |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `operId` | bigint | FK→[Oper](#crs-oper) NOT NULL |  |
| `operSeqId` | bigint | FK→[OperSeq](#crs-operseq) NOT NULL |  |
| `operUnitId` | bigint | FK→[OperUnit](#crs-operunit) NOT NULL |  |
| `nextQSId` | bigint | FK→[UnitQS](#crs-unitqs) |  |
| `nextQuantityQSId` | bigint | FK→[UnitQS](#crs-unitqs) |  |
| `nextStoreQSId` | bigint | FK→[UnitQS](#crs-unitqs) |  |
| `prevQSId` | bigint | FK→[UnitQS](#crs-unitqs) |  |
| `prevQuantityQSId` | bigint | FK→[UnitQS](#crs-unitqs) |  |
| `prevStoreQSId` | bigint | FK→[UnitQS](#crs-unitqs) |  |

</details>

### Интеграция и служебное

<details><summary><code><b>Counter</b></code> — Счётчик (нумератор) <sub>(8 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `numeratorVersionCode` | varchar(260) | NOT NULL |  |
| `counterKey` | varchar(512) | NOT NULL |  |
| `curNum` | bigint | NOT NULL |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>CounterNum</b></code> — Текущий номер счётчика <sub>(13 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `counterId` | bigint | FK→[Counter](#crs-counter) NOT NULL |  |
| `num` | bigint | NOT NULL | Номер |
| `entityAttrCode` | varchar(256) |  |  |
| `templateNum` | varchar(512) |  |  |
| `reservationDateFn` | timestamptz | NOT NULL |  |
| `reservationBy` | varchar(256) | NOT NULL |  |
| `confirmationAt` | timestamptz |  |  |
| `confirmationBy` | varchar(256) |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>FileInfo</b></code> — Файл (вложение) <sub>(15 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `fileName` | text | NOT NULL | Имя файла |
| `size` | bigint | NOT NULL | Размер файла |
| `mimeType` | text | NOT NULL | MIME-тип |
| `bucketName` | text | NOT NULL | Имя корзины |
| `tag` | text | NOT NULL | Тэг |
| `objectName` | text | NOT NULL | Имя объекта в корзине |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `docId` | bigint |  | Идентификатор внутреннего документа в СУПП |
| `exDocId` | text |  | Внешний идентификатор документа. Заполняется для интеграционного потока ТСД на ТМЦ |
| `exId` | text |  | Идентификатор записи из внешней системы |
| `isDeleted` | boolean | NOT NULL | Признак удаления файла |
| `id` | uuid | **PK** NOT NULL | Идентификатор |

</details>

<details><summary><code><b>SettingsExtraInfo</b></code> — Настройки (доп. информация) <sub>(8 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `pdiId` | bigint | FK→[Pdi](#crs-pdi) NOT NULL |  |
| `dopCharacteristicId` | bigint | NOT NULL |  |
| `valueTarget` | text |  |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `updatedBy` | uuid |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>SystemGenEvent</b></code> — Системное событие <sub>(9 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `entityId` | bigint | NOT NULL |  |
| `eventType` | varchar(32) | NOT NULL |  |
| `eventKey` | varchar(255) |  |  |
| `inputParameters` | text | NOT NULL |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>SystemHistory</b></code> — История системы <sub>(11 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `entity` | varchar(32) | NOT NULL |  |
| `entityCode` | varchar(320) |  |  |
| `entityId` | bigint |  |  |
| `mode` | varchar(32) | NOT NULL |  |
| `afterData` | text |  |  |
| `beforeData` | text |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>XTranLog</b></code> — Журнал распределённых транзакций <sub>(6 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `tableName` | varchar(32) | NOT NULL |  |
| `tableRecordId` | bigint | NOT NULL |  |
| `xTranId` | bigint | NOT NULL |  |
| `xTranType` | varchar(32) | NOT NULL |  |
| `data` | text |  | Данные о записи в формате json |

</details>

### Операции производства

<details><summary><code><b>Oper</b></code> — Производственная операция (ЦХП) <sub>(32 атр., 20 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `pmdlOperCode` | varchar(128) | NOT NULL | Код операции (PMDL) |
| `state` | varchar(32) | NOT NULL | Состояние |
| `acceptDate` | timestamptz |  |  |
| `acceptProdDate` | date |  |  |
| `acceptShift` | integer |  |  |
| `acceptCrew` | varchar(10) |  |  |
| `acceptUser` | varchar(256) |  |  |
| `countOperSeq` | integer | NOT NULL |  |
| `countGroupUnit` | integer | NOT NULL |  |
| `minDateSt` | timestamptz | NOT NULL |  |
| `minProdDate` | date | NOT NULL |  |
| `minShift` | integer | NOT NULL |  |
| `minCrew` | varchar(10) | NOT NULL |  |
| `maxDateFn` | timestamptz | NOT NULL |  |
| `maxProdDate` | date | NOT NULL |  |
| `maxShift` | integer | NOT NULL |  |
| `maxCrew` | varchar(10) | NOT NULL |  |
| `sumDur` | integer | NOT NULL |  |
| `diffBalanceProc` | numeric(5,1) |  |  |
| `diffBalanceVal` | numeric(10,1) |  |  |
| `docId` | bigint | FK→[Doc](#crs-doc) | Идентификатор документа |
| `docPosStatusId` | bigint | FK→[DocPosStatus](#crs-docposstatus) |  |
| `uniqHash` | varchar(64) | NOT NULL |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `isTech` | boolean | NOT NULL |  |
| `packType` | varchar(32) |  |  |
| `isCloseDocVersion` | boolean | NOT NULL |  |
| `autoChangeDocPosId` | bigint | FK→[DocPos](#crs-docpos) |  |

</details>

<details><summary><code><b>OperEng</b></code> — Оборудование в операции <sub>(9 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `operSeqId` | bigint | FK→[OperSeq](#crs-operseq) NOT NULL |  |
| `operId` | bigint | FK→[Oper](#crs-oper) NOT NULL |  |
| `pmdlOperDetailResourceCode` | varchar(384) | NOT NULL |  |
| `val` | numeric(18,6) | NOT NULL |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>OperEquipmentAccessory</b></code> — Оснастка оборудования операции <sub>(9 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `operSeqId` | bigint | FK→[OperSeq](#crs-operseq) NOT NULL |  |
| `operId` | bigint | FK→[Oper](#crs-oper) NOT NULL |  |
| `pmdlEquipmentAccessoryCode` | varchar(128) | NOT NULL |  |
| `val` | varchar(512) |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>OperGroupUnit</b></code> — Группа ЕДИ операции <sub>(8 атр., 3 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `operId` | bigint | FK→[Oper](#crs-oper) NOT NULL |  |
| `kx` | numeric(9,8) | NOT NULL |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `techStageId` | bigint |  |  |

</details>

<details><summary><code><b>OperMaterial</b></code> — Материал операции <sub>(14 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `code` | varchar(224) | **PK** NOT NULL |  |
| `materialCode` | varchar(64) | FK→[Material](#crs-material) NOT NULL |  |
| `opCode` | varchar(128) | NOT NULL |  |
| `sign` | varchar(32) | NOT NULL |  |
| `isMainMaterial` | boolean | NOT NULL |  |
| `isCalcBalance` | boolean | NOT NULL |  |
| `isWithRemain` | boolean | NOT NULL |  |
| `fixTotal` | boolean | NOT NULL |  |
| `fixChem` | boolean | NOT NULL |  |
| `mainUomFormulaCode` | varchar(64) |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>OperRule</b></code> — Правило операции <sub>(8 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `code` | varchar(128) | **PK** NOT NULL |  |
| `opCode` | varchar(128) | NOT NULL |  |
| `optionNumber` | integer | NOT NULL |  |
| `mainOption` | boolean | NOT NULL |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>OperRuleMaterial</b></code> — Материал по правилу операции <sub>(12 атр., 3 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `ruleCode` | varchar(128) | FK→[OperRule](#crs-operrule) NOT NULL |  |
| `opCode` | varchar(128) | NOT NULL |  |
| `opMaterialCode` | varchar(224) | FK→[OperMaterial](#crs-opermaterial) NOT NULL |  |
| `materialCode` | varchar(64) | FK→[Material](#crs-material) NOT NULL |  |
| `amountMin` | integer |  |  |
| `amountMax` | integer |  |  |
| `materialVarious` | boolean | NOT NULL |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>OperSeq</b></code> — Серия операции (рапорт) <sub>(140 атр., 13 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `operId` | bigint | FK→[Oper](#crs-oper) NOT NULL |  |
| `pmdlOperSeqCode` | varchar(256) | NOT NULL |  |
| `dateSt` | timestamptz | NOT NULL |  |
| `stProdDate` | date | NOT NULL |  |
| `stShift` | integer | NOT NULL |  |
| `stCrew` | varchar(10) | NOT NULL |  |
| `dateFn` | timestamptz | NOT NULL |  |
| `fnProdDate` | date | NOT NULL |  |
| `fnShift` | integer | NOT NULL |  |
| `fnCrew` | varchar(10) | NOT NULL |  |
| `dur` | integer | NOT NULL |  |
| `seqNum` | integer | NOT NULL | Порядковый номер |
| `equipmentNum` | integer |  | Номер оборудования |
| `prOS1` | text |  |  |
| `prOS2` | text |  |  |
| `prOS3` | text |  |  |
| `prOS4` | text |  |  |
| `prOS5` | text |  |  |
| `prOS6` | text |  |  |
| `prOS7` | text |  |  |
| `prOS8` | text |  |  |
| `prOS9` | text |  |  |
| `prOS10` | text |  |  |
| `prOS11` | text |  |  |
| `prOS12` | text |  |  |
| `prOS13` | text |  |  |
| `prOS14` | text |  |  |
| `prOS15` | text |  |  |
| `prOS16` | text |  |  |
| `prOS17` | text |  |  |
| `prOS18` | text |  |  |
| `prOS19` | text |  |  |
| `prOS20` | text |  |  |
| `prOI1` | bigint |  |  |
| `prOI2` | bigint |  |  |
| `prOI3` | bigint |  |  |
| `prOI4` | bigint |  |  |
| `prOI5` | bigint |  |  |
| `prOI6` | bigint |  |  |
| `prOI7` | bigint |  |  |
| `prOI8` | bigint |  |  |
| `prOI9` | bigint |  |  |
| `prOI10` | bigint |  |  |
| `prOI11` | bigint |  |  |
| `prOI12` | bigint |  |  |
| `prOI13` | bigint |  |  |
| `prOI14` | bigint |  |  |
| `prOI15` | bigint |  |  |
| `prOI16` | bigint |  |  |
| `prOI17` | bigint |  |  |
| `prOI18` | bigint |  |  |
| `prOI19` | bigint |  |  |
| `prOI20` | bigint |  |  |
| `prOF1` | numeric(18,6) |  |  |
| `prOF2` | numeric(18,6) |  |  |
| `prOF3` | numeric(18,6) |  |  |
| `prOF4` | numeric(18,6) |  |  |
| `prOF5` | numeric(18,6) |  |  |
| `prOF6` | numeric(18,6) |  |  |
| `prOF7` | numeric(18,6) |  |  |
| `prOF8` | numeric(18,6) |  |  |
| `prOF9` | numeric(18,6) |  |  |
| `prOF10` | numeric(18,6) |  |  |
| `prOF11` | numeric(18,6) |  |  |
| `prOF12` | numeric(18,6) |  |  |
| `prOF13` | numeric(18,6) |  |  |
| `prOF14` | numeric(18,6) |  |  |
| `prOF15` | numeric(18,6) |  |  |
| `prOF16` | numeric(18,6) |  |  |
| `prOF17` | numeric(18,6) |  |  |
| `prOF18` | numeric(18,6) |  |  |
| `prOF19` | numeric(18,6) |  |  |
| `prOF20` | numeric(18,6) |  |  |
| `prOT1` | timestamptz |  |  |
| `prOT2` | timestamptz |  |  |
| `prOT3` | timestamptz |  |  |
| `prOT4` | timestamptz |  |  |
| `prOT5` | timestamptz |  |  |
| `prOT6` | timestamptz |  |  |
| `prOT7` | timestamptz |  |  |
| `prOT8` | timestamptz |  |  |
| `prOT9` | timestamptz |  |  |
| `prOT10` | timestamptz |  |  |
| `prOT11` | timestamptz |  |  |
| `prOT12` | timestamptz |  |  |
| `prOT13` | timestamptz |  |  |
| `prOT14` | timestamptz |  |  |
| `prOT15` | timestamptz |  |  |
| `prOT16` | timestamptz |  |  |
| `prOT17` | timestamptz |  |  |
| `prOT18` | timestamptz |  |  |
| `prOT19` | timestamptz |  |  |
| `prOT20` | timestamptz |  |  |
| `prOD1` | date |  |  |
| `prOD2` | date |  |  |
| `prOD3` | date |  |  |
| `prOD4` | date |  |  |
| `prOD5` | date |  |  |
| `prOD6` | date |  |  |
| `prOD7` | date |  |  |
| `prOD8` | date |  |  |
| `prOD9` | date |  |  |
| `prOD10` | date |  |  |
| `prOD11` | date |  |  |
| `prOD12` | date |  |  |
| `prOD13` | date |  |  |
| `prOD14` | date |  |  |
| `prOD15` | date |  |  |
| `prOD16` | date |  |  |
| `prOD17` | date |  |  |
| `prOD18` | date |  |  |
| `prOD19` | date |  |  |
| `prOD20` | date |  |  |
| `prOB1` | boolean |  |  |
| `prOB2` | boolean |  |  |
| `prOB3` | boolean |  |  |
| `prOB4` | boolean |  |  |
| `prOB5` | boolean |  |  |
| `prOB6` | boolean |  |  |
| `prOB7` | boolean |  |  |
| `prOB8` | boolean |  |  |
| `prOB9` | boolean |  |  |
| `prOB10` | boolean |  |  |
| `prOB11` | boolean |  |  |
| `prOB12` | boolean |  |  |
| `prOB13` | boolean |  |  |
| `prOB14` | boolean |  |  |
| `prOB15` | boolean |  |  |
| `prOB16` | boolean |  |  |
| `prOB17` | boolean |  |  |
| `prOB18` | boolean |  |  |
| `prOB19` | boolean |  |  |
| `prOB20` | boolean |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `equipmentCode` | varchar(64) |  | Код оборудования/агрегата |
| `equipmentMode` | varchar(64) |  |  |

</details>

<details><summary><code><b>OperSeqAttr</b></code> — Атрибут серии операции <sub>(17 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `operSeqId` | bigint | FK→[OperSeq](#crs-operseq) NOT NULL |  |
| `type` | varchar(32) | NOT NULL | Тип |
| `pmdlGlobalAttrCode` | varchar(64) | NOT NULL |  |
| `pmdlLocalAttrCode` | varchar(353) | NOT NULL |  |
| `prName` | varchar(64) |  |  |
| `valS` | text |  |  |
| `valI` | bigint |  |  |
| `valF` | numeric(18,6) |  |  |
| `valT` | timestamptz |  |  |
| `valD` | date |  |  |
| `valB` | boolean |  |  |
| `isValid` | boolean | NOT NULL |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>OperStaff</b></code> — Персонал серии операции <sub>(9 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `operSeqId` | bigint | FK→[OperSeq](#crs-operseq) NOT NULL |  |
| `operId` | bigint | FK→[Oper](#crs-oper) NOT NULL |  |
| `pmdlOperDetailStaffCode` | varchar(384) | NOT NULL |  |
| `userId` | varchar(256) | NOT NULL |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>OperTool</b></code> — Инструмент серии операции <sub>(11 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `operSeqId` | bigint | FK→[OperSeq](#crs-operseq) NOT NULL |  |
| `operId` | bigint | FK→[Oper](#crs-oper) NOT NULL |  |
| `pmdlOperDetailToolCode` | varchar(320) | NOT NULL |  |
| `equipmentNum` | integer |  | Номер оборудования |
| `pmdlEquipmentAccessoryCode` | varchar(128) |  |  |
| `val` | varchar(512) |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>OperUnit</b></code> — Единица хранения (ЕДИ) в операции <sub>(166 атр., 10 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `operGroupUnitId` | bigint | FK→[OperGroupUnit](#crs-opergroupunit) |  |
| `operSeqId` | bigint | FK→[OperSeq](#crs-operseq) NOT NULL |  |
| `operId` | bigint | FK→[Oper](#crs-oper) NOT NULL |  |
| `pmdlOperMaterialCode` | varchar(224) |  |  |
| `pmdlMaterialCode` | varchar(64) | NOT NULL | Код материала (PMDL/ЕДИС) |
| `storyAction` | varchar(32) | NOT NULL |  |
| `quantityAction` | varchar(32) | NOT NULL |  |
| `amountType` | varchar(32) | NOT NULL |  |
| `unitId` | bigint | FK→[Unit](#crs-unit) |  |
| `linkToProdId` | bigint |  |  |
| `num` | integer |  | Номер |
| `amount` | integer |  |  |
| `factVal` | numeric(18,6) |  |  |
| `packVal` | numeric(18,6) |  |  |
| `privateChemId` | bigint | FK→[Chem](#crs-chem) |  |
| `balanceVal` | numeric(18,6) |  |  |
| `posX` | integer |  |  |
| `posY` | integer |  |  |
| `posZ` | integer |  |  |
| `pmdlZoneCode` | varchar(64) |  |  |
| `zoneNum` | bigint |  |  |
| `zoneZ` | bigint |  |  |
| `pmdlTaraCode` | varchar(64) |  |  |
| `taraNum` | bigint |  |  |
| `pmdlStandCode` | varchar(64) |  |  |
| `qual` | varchar(128) |  |  |
| `isFixPrivateChem` | boolean | NOT NULL |  |
| `isChangeTare` | boolean | NOT NULL |  |
| `isChangeZone` | boolean | NOT NULL |  |
| `isChangeQual` | boolean | NOT NULL |  |
| `isLinkDoc` | boolean | NOT NULL |  |
| `isUnlinkDoc` | boolean | NOT NULL |  |
| `isGroupMat` | boolean | NOT NULL |  |
| `isUngroupMat` | boolean | NOT NULL |  |
| `prUS1` | text |  |  |
| `prUS2` | text |  |  |
| `prUS3` | text |  |  |
| `prUS4` | text |  |  |
| `prUS5` | text |  |  |
| `prUS6` | text |  |  |
| `prUS7` | text |  |  |
| `prUS8` | text |  |  |
| `prUS9` | text |  |  |
| `prUS10` | text |  |  |
| `prUS11` | text |  |  |
| `prUS12` | text |  |  |
| `prUS13` | text |  |  |
| `prUS14` | text |  |  |
| `prUS15` | text |  |  |
| `prUS16` | text |  |  |
| `prUS17` | text |  |  |
| `prUS18` | text |  |  |
| `prUS19` | text |  |  |
| `prUS20` | text |  |  |
| `prUI1` | bigint |  |  |
| `prUI2` | bigint |  |  |
| `prUI3` | bigint |  |  |
| `prUI4` | bigint |  |  |
| `prUI5` | bigint |  |  |
| `prUI6` | bigint |  |  |
| `prUI7` | bigint |  |  |
| `prUI8` | bigint |  |  |
| `prUI9` | bigint |  |  |
| `prUI10` | bigint |  |  |
| `prUI11` | bigint |  |  |
| `prUI12` | bigint |  |  |
| `prUI13` | bigint |  |  |
| `prUI14` | bigint |  |  |
| `prUI15` | bigint |  |  |
| `prUI16` | bigint |  |  |
| `prUI17` | bigint |  |  |
| `prUI18` | bigint |  |  |
| `prUI19` | bigint |  |  |
| `prUI20` | bigint |  |  |
| `prUF1` | numeric(18,6) |  |  |
| `prUF2` | numeric(18,6) |  |  |
| `prUF3` | numeric(18,6) |  |  |
| `prUF4` | numeric(18,6) |  |  |
| `prUF5` | numeric(18,6) |  |  |
| `prUF6` | numeric(18,6) |  |  |
| `prUF7` | numeric(18,6) |  |  |
| `prUF8` | numeric(18,6) |  |  |
| `prUF9` | numeric(18,6) |  |  |
| `prUF10` | numeric(18,6) |  |  |
| `prUF11` | numeric(18,6) |  |  |
| `prUF12` | numeric(18,6) |  |  |
| `prUF13` | numeric(18,6) |  |  |
| `prUF14` | numeric(18,6) |  |  |
| `prUF15` | numeric(18,6) |  |  |
| `prUF16` | numeric(18,6) |  |  |
| `prUF17` | numeric(18,6) |  |  |
| `prUF18` | numeric(18,6) |  |  |
| `prUF19` | numeric(18,6) |  |  |
| `prUF20` | numeric(18,6) |  |  |
| `prUT1` | timestamptz |  |  |
| `prUT2` | timestamptz |  |  |
| `prUT3` | timestamptz |  |  |
| `prUT4` | timestamptz |  |  |
| `prUT5` | timestamptz |  |  |
| `prUT6` | timestamptz |  |  |
| `prUT7` | timestamptz |  |  |
| `prUT8` | timestamptz |  |  |
| `prUT9` | timestamptz |  |  |
| `prUT10` | timestamptz |  |  |
| `prUT11` | timestamptz |  |  |
| `prUT12` | timestamptz |  |  |
| `prUT13` | timestamptz |  |  |
| `prUT14` | timestamptz |  |  |
| `prUT15` | timestamptz |  |  |
| `prUT16` | timestamptz |  |  |
| `prUT17` | timestamptz |  |  |
| `prUT18` | timestamptz |  |  |
| `prUT19` | timestamptz |  |  |
| `prUT20` | timestamptz |  |  |
| `prUD1` | date |  |  |
| `prUD2` | date |  |  |
| `prUD3` | date |  |  |
| `prUD4` | date |  |  |
| `prUD5` | date |  |  |
| `prUD6` | date |  |  |
| `prUD7` | date |  |  |
| `prUD8` | date |  |  |
| `prUD9` | date |  |  |
| `prUD10` | date |  |  |
| `prUD11` | date |  |  |
| `prUD12` | date |  |  |
| `prUD13` | date |  |  |
| `prUD14` | date |  |  |
| `prUD15` | date |  |  |
| `prUD16` | date |  |  |
| `prUD17` | date |  |  |
| `prUD18` | date |  |  |
| `prUD19` | date |  |  |
| `prUD20` | date |  |  |
| `prUB1` | boolean |  |  |
| `prUB2` | boolean |  |  |
| `prUB3` | boolean |  |  |
| `prUB4` | boolean |  |  |
| `prUB5` | boolean |  |  |
| `prUB6` | boolean |  |  |
| `prUB7` | boolean |  |  |
| `prUB8` | boolean |  |  |
| `prUB9` | boolean |  |  |
| `prUB10` | boolean |  |  |
| `prUB11` | boolean |  |  |
| `prUB12` | boolean |  |  |
| `prUB13` | boolean |  |  |
| `prUB14` | boolean |  |  |
| `prUB15` | boolean |  |  |
| `prUB16` | boolean |  |  |
| `prUB17` | boolean |  |  |
| `prUB18` | boolean |  |  |
| `prUB19` | boolean |  |  |
| `prUB20` | boolean |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `isMainMaterial` | boolean | NOT NULL |  |
| `isRemainder` | boolean |  |  |
| `materialFlow` | varchar(32) |  |  |
| `theorVal` | numeric(18,6) |  |  |
| `OperId1` | bigint |  |  |
| `OperSeqId1` | bigint |  |  |
| `isPack` | boolean | NOT NULL |  |

</details>

<details><summary><code><b>OperUnitAttr</b></code> — Атрибут ЕДИ операции <sub>(20 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `operUnitId` | bigint | FK→[OperUnit](#crs-operunit) NOT NULL |  |
| `pmdlGlobalAttrCode` | varchar(64) | NOT NULL |  |
| `pmdlLocalAttrCode` | varchar(353) | NOT NULL |  |
| `prName` | varchar(64) |  |  |
| `valS` | text |  |  |
| `valI` | bigint |  |  |
| `valF` | numeric(18,6) |  |  |
| `valT` | timestamptz |  |  |
| `valD` | date |  |  |
| `valB` | boolean |  |  |
| `isValid` | boolean | NOT NULL |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `OperUnitId1` | bigint |  |  |
| `isClear` | boolean | NOT NULL |  |
| `isMatCreate` | boolean | NOT NULL |  |
| `isChanged` | boolean | NOT NULL |  |

</details>

<details><summary><code><b>OperationEmployee</b></code> — Сотрудник на операции <sub>(16 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `operSeqId` | bigint | FK→[OperSeq](#crs-operseq) NOT NULL |  |
| `employeeId` | varchar(256) | NOT NULL |  |
| `lastName` | varchar(128) | NOT NULL |  |
| `firstName` | varchar(128) | NOT NULL |  |
| `middleName` | varchar(128) | NOT NULL |  |
| `jobTitle` | varchar(128) | NOT NULL |  |
| `crew` | varchar(12) | NOT NULL | Бригада |
| `shift` | bigint | NOT NULL | Номер смены |
| `timesheetNumber` | varchar(128) | NOT NULL |  |
| `startWork` | timestamptz | NOT NULL |  |
| `endWork` | timestamptz | NOT NULL |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>OperationShift</b></code> — Смена операции <sub>(9 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `shiftSheduleId` | bigint | FK→[ShiftShedule](#crs-shiftshedule) NOT NULL |  |
| `operSeqId` | bigint | FK→[OperSeq](#crs-operseq) NOT NULL |  |
| `startOper` | timestamptz | NOT NULL |  |
| `endOper` | timestamptz | NOT NULL |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>PDO</b></code> — ПДО (план/факт по операциям) <sub>(8 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | uuid | **PK** NOT NULL | Идентификатор |
| `dataType` | varchar(64) | NOT NULL |  |
| `sentDate` | timestamptz | NOT NULL |  |
| `operSeqId` | bigint | FK→[OperSeq](#crs-operseq) |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>PDOPosition</b></code> — Позиция ПДО <sub>(9 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `pDOId` | uuid | FK→[PDO](#crs-pdo) NOT NULL |  |
| `codeParameter` | varchar(64) | NOT NULL |  |
| `parameterValue` | varchar(256) | NOT NULL |  |
| `parameterValueManual` | varchar(256) |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>Pdi</b></code> — ПДИ (партия/идентификатор) <sub>(12 атр., 4 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `docPosId` | bigint | FK→[DocPos](#crs-docpos) NOT NULL |  |
| `docPosUnitId` | bigint | FK→[DocPosUnit](#crs-docposunit) NOT NULL |  |
| `equipmentCode` | varchar(64) | NOT NULL | Код оборудования/агрегата |
| `transferDate` | timestamptz |  |  |
| `setpointStatus` | varchar(32) | NOT NULL |  |
| `isTransferredToKhtd` | boolean | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `updatedBy` | uuid |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `errorMessageFromTechNSI` | varchar(1024) |  |  |

</details>

### Персонал и смены

<details><summary><code><b>Personal</b></code> — Персонал (сотрудник) <sub>(8 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `shiftSheduleId` | bigint | FK→[ShiftShedule](#crs-shiftshedule) NOT NULL |  |
| `employeeId` | varchar(256) | NOT NULL |  |
| `storeCode` | varchar(64) | NOT NULL |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>ShiftShedule</b></code> — График сменности <sub>(10 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `shopCode` | varchar(64) | NOT NULL | Код цеха |
| `shiftDateStart` | timestamptz | NOT NULL |  |
| `shiftDateEnd` | timestamptz | NOT NULL |  |
| `workSheduleCode1C` | varchar(256) | NOT NULL |  |
| `shift` | bigint | NOT NULL | Номер смены |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>Substitution</b></code> — Замещение (персонал) <sub>(11 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `shopCode` | varchar(64) | NOT NULL | Код цеха |
| `substituteEmployeeId` | varchar(256) | NOT NULL |  |
| `replacedEmployeeId` | varchar(256) | NOT NULL |  |
| `startDate` | timestamptz | NOT NULL | Начало (дата/время) |
| `endDate` | timestamptz | NOT NULL | Окончание (дата/время) |
| `isManuallyAdded` | boolean | NOT NULL |  |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |

</details>

### Прочее

<details><summary><code><b>CorrectDoc</b></code> <sub>(7 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `productionStageGuid` | varchar(64) | NOT NULL |  |
| `diviationGetSupr` | numeric(15,3) |  |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `updatedBy` | uuid |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

### Справочники

<details><summary><code><b>RefAggregate</b></code> — Справочник агрегатов/оборудования <sub>(7 атр., 5 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `personalId` | bigint | FK→[Personal](#crs-personal) NOT NULL |  |
| `equipmentCode` | varchar(64) | NOT NULL | Код оборудования/агрегата |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

### Статистика

<details><summary><code><b>DailyStat</b></code> — Дневная статистика (заголовок) <sub>(9 атр., 5 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `date` | date | NOT NULL |  |
| `status` | varchar(32) | NOT NULL | Статус |
| `isManualRun` | boolean | NOT NULL |  |
| `dateUpdate` | timestamptz |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>DailyStatDocSummary</b></code> — Дневная сводка по документам <sub>(12 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `dailyStatId` | bigint | FK→[DailyStat](#crs-dailystat) NOT NULL |  |
| `docCode` | varchar(64) | NOT NULL |  |
| `statusCode` | varchar(256) | NOT NULL |  |
| `count` | bigint | NOT NULL |  |
| `positionsCount` | bigint | NOT NULL |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `amount` | bigint | NOT NULL |  |
| `materialCode` | varchar(64) | NOT NULL |  |

</details>

<details><summary><code><b>DailyStatEquipmentSummary</b></code> — Дневная сводка по оборудованию <sub>(11 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `dailyStatId` | bigint | FK→[DailyStat](#crs-dailystat) NOT NULL |  |
| `equipmentCode` | varchar(64) | NOT NULL | Код оборудования/агрегата |
| `count` | bigint | NOT NULL |  |
| `sumDur` | bigint | NOT NULL |  |
| `workMode` | varchar(64) |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `equipmentNum` | integer |  | Номер оборудования |

</details>

<details><summary><code><b>DailyStatMaterialAvailability</b></code> — Наличие материалов по видам <sub>(12 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `dailyStatId` | bigint | FK→[DailyStat](#crs-dailystat) NOT NULL |  |
| `zoneCode` | varchar(64) | NOT NULL |  |
| `materialCode` | varchar(64) | NOT NULL |  |
| `amount` | bigint |  |  |
| `total` | numeric | NOT NULL |  |
| `qual` | varchar(128) |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `count` | bigint |  |  |

</details>

<details><summary><code><b>DailyStatMaterialSummary</b></code> — Дневная сводка по материалам <sub>(10 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `dailyStatId` | bigint | FK→[DailyStat](#crs-dailystat) NOT NULL |  |
| `flowName` | varchar(32) | NOT NULL |  |
| `materialCode` | varchar(64) |  |  |
| `amount` | bigint |  |  |
| `total` | numeric |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>DailyStatOperSummary</b></code> — Дневная сводка по операциям <sub>(10 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `dailyStatId` | bigint | FK→[DailyStat](#crs-dailystat) NOT NULL |  |
| `opCode` | varchar(128) |  |  |
| `operPartCode` | varchar(256) |  |  |
| `systemOpType` | varchar(32) |  |  |
| `count` | bigint |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>PlannedIndicator</b></code> — Плановый показатель <sub>(8 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `indicator` | varchar(32) | NOT NULL |  |
| `dateIndicator` | timestamptz | NOT NULL |  |
| `valuePlan` | numeric(18,3) | NOT NULL |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

## demo (`demo`) — 4 сущностей

### Прочее

<details><summary><code><b>DemoCustomer</b></code> — Покупатель. <i>Покупатель</i> <sub>(3 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `Id` | integer | **PK** NOT NULL |  |
| `Name` | varchar(128) | NOT NULL |  |
| `Email` | varchar(256) |  |  |

</details>

<details><summary><code><b>DemoOrder</b></code> — Заказ покупателя. <i>Заказ покупателя</i> <sub>(4 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `Id` | integer | **PK** NOT NULL |  |
| `CustomerId` | integer | FK→[DemoCustomer](#demo-democustomer) NOT NULL | Кто оформил заказ |
| `CreatedAt` | timestamptz | NOT NULL |  |
| `Status` | varchar(16) | NOT NULL |  |

</details>

<details><summary><code><b>DemoOrderItem</b></code> — Позиция заказа. <i>Позиция заказа</i> <sub>(4 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `Id` | integer | **PK** NOT NULL |  |
| `OrderId` | integer | FK→[DemoOrder](#demo-demoorder) NOT NULL |  |
| `ProductId` | integer | FK→[DemoProduct](#demo-demoproduct) NOT NULL | Какой товар |
| `Qty` | integer | NOT NULL |  |

</details>

<details><summary><code><b>DemoProduct</b></code> — Товар в каталоге. <i>Товар в каталоге</i> <sub>(4 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `Id` | integer | **PK** NOT NULL |  |
| `Code` | varchar(32) | UK NOT NULL | Артикул (уникальный) |
| `Title` | text |  |  |
| `Price` | numeric(12,2) | NOT NULL |  |

</details>

## Мониторинг (pulse) (`pulse`) — 40 сущностей

### Логистика (вагоны/авто)

<details><summary><code><b>OperatorOfRailcar</b></code> — Оператор вагона <sub>(6 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `value` | text | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>OwnerOfRailcar</b></code> — Владелец вагона <sub>(6 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `value` | text | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>Railcar</b></code> — Вагон <sub>(18 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `num` | varchar(8) | NOT NULL | Номер |
| `loadCapacity` | numeric(18,6) |  |  |
| `tare` | numeric(18,6) |  |  |
| `volume` | numeric(18,6) |  |  |
| `mileage` | bigint |  |  |
| `axisCount` | bigint |  |  |
| `state` | varchar(32) |  | Состояние |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |
| `Operator` | text |  |  |
| `TransportTaskId` | bigint | NOT NULL |  |
| `owner` | text |  |  |
| `station` | text |  |  |
| `type` | text | NOT NULL | Тип |
| `nextRepairDate` | timestamptz |  |  |

</details>

<details><summary><code><b>RailcarHistory</b></code> — История перемещений вагона <sub>(9 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `railcarId` | bigint | FK→[Railcar](#pulse-railcar) NOT NULL |  |
| `arrivalAt` | timestamptz | NOT NULL |  |
| `departureAt` | timestamptz |  |  |
| `transportTaskId` | bigint |  |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>StationOfRailcar</b></code> — Станция вагона <sub>(6 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `value` | text | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>Trailer</b></code> — Прицеп <sub>(8 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `vehicleMovementHistoryId` | bigint | FK→[VehicleMovementHistory](#pulse-vehiclemovementhistory) NOT NULL |  |
| `trailerRegNum` | text | NOT NULL |  |
| `trailerType` | text |  |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>TrailerOfType</b></code> — Прицеп (тип) <sub>(6 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `value` | text | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>TypeOfRailcar</b></code> — Тип вагона <sub>(6 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `value` | text | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>Vehicle</b></code> — Транспортное средство <sub>(8 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `regNum` | text | NOT NULL |  |
| `vehicleModel` | text | NOT NULL |  |
| `capacity` | numeric(18,6) |  |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>VehicleCarrierOrForwarder</b></code> — Перевозчик / экспедитор <sub>(6 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `value` | text | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>VehicleConsignee</b></code> — Грузополучатель <sub>(6 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `value` | text | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>VehicleMovementHistory</b></code> — История движения ТС <sub>(13 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `workshopId` | bigint |  |  |
| `vehicleId` | bigint | FK→[Vehicle](#pulse-vehicle) NOT NULL |  |
| `entryDate` | timestamptz | NOT NULL |  |
| `exitDate` | timestamptz |  |  |
| `driverFullName` | text |  |  |
| `consignee` | text |  |  |
| `carrierOrForwarder` | text |  |  |
| `externalVehicleMovementHistoryId` | bigint |  |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>VehicleOfModel</b></code> — Модель ТС <sub>(6 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `value` | text | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

### Оборудование и оснастка

<details><summary><code><b>AddEquipmentState</b></code> — Состояние доп. оборудования (сигналы) <sub>(12 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `idPoint` | bigint | NOT NULL |  |
| `nameAddEquipment` | varchar(256) | NOT NULL |  |
| `valueDatetime` | timestamptz | NOT NULL |  |
| `eventDatetime` | timestamptz | NOT NULL |  |
| `value` | numeric(18,6) |  |  |
| `thresholdValueMin` | numeric(8,1) | NOT NULL |  |
| `status` | varchar(32) | NOT NULL | Статус |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>CraneConditionHistory</b></code> — История состояния кранов <sub>(11 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `equipmentCode` | varchar(64) | NOT NULL | Код оборудования/агрегата |
| `craneStatus` | varchar(32) | NOT NULL |  |
| `craneStatusLocalize` | varchar(512) | NOT NULL |  |
| `eventDetails` | text |  |  |
| `isConnect` | boolean | NOT NULL |  |
| `connectionStatusTimestamp` | timestamptz |  |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>EquipmentTotals</b></code> — Итоги работы оборудования (смена) <sub>(21 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `monthYear` | varchar(8) | NOT NULL |  |
| `shop` | varchar(64) | NOT NULL |  |
| `equipment` | varchar(64) | NOT NULL |  |
| `plan` | numeric(15,3) | NOT NULL |  |
| `factTons` | numeric(15,3) | NOT NULL |  |
| `factUnits` | bigint | NOT NULL |  |
| `factWorkHours` | numeric(15,3) | NOT NULL |  |
| `technoDowntime` | numeric(15,3) | NOT NULL |  |
| `unplannedMaintenance` | numeric(15,3) | NOT NULL |  |
| `maintenance` | numeric(15,3) | NOT NULL |  |
| `otherDowntime` | numeric(15,3) | NOT NULL |  |
| `kG` | numeric(15,3) | NOT NULL |  |
| `kP` | numeric(15,3) | NOT NULL |  |
| `kK` | numeric(15,3) | NOT NULL |  |
| `oEE` | numeric(15,3) | NOT NULL |  |
| `throughput` | numeric(15,3) | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>TechnicalMetricRecord</b></code> — Запись технических метрик <sub>(12 атр., 3 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор группы полученных показателей |
| `equipmentCode` | varchar(64) | NOT NULL | Код оборудования |
| `workOperationId` | bigint | FK→[WorkOperation](#pulse-workoperation) | Идентификатор рабочей операции |
| `coilId` | varchar(32) |  | Идентификатор рулона |
| `codeMessage` | varchar(16) | NOT NULL | Код сообщения |
| `groupType` | varchar(64) |  | Тип группы |
| `groupKey` | varchar(64) |  | Тип группы |
| `eventDateTime` | timestamptz |  | Дата и время отправки сообщения |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>TechnicalMetricValue</b></code> — Значение технической метрики <sub>(14 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор значения показателя |
| `technicalMetricRecordId` | bigint | FK→[TechnicalMetricRecord](#pulse-technicalmetricrecord) NOT NULL | Идентификатор группы полученных показателей |
| `codeParameter` | varchar(64) | NOT NULL | Идентификатор показателя |
| `intValue` | bigint |  | Значение int |
| `floatValue` | double precision |  | Значение float |
| `stringValue` | text |  | Значение string |
| `dateValue` | timestamptz |  | Значение date |
| `timeValue` | time without time zone |  | Значение time |
| `dateTimeValue` | timestamptz |  | Значение datetime |
| `boolValue` | boolean |  | Значение bool |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>ToolingGrindingJournal</b></code> — Журнал шлифовки инструмента (валков) <sub>(17 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор записи |
| `toolingNum` | text | NOT NULL | Номер оснастки |
| `setNumber` | varchar(50) |  | Номер комплекта |
| `preGrindingDiameter` | numeric(10,3) |  | Диаметр до шлифовки, мм |
| `postGrindingDiameter` | numeric(10,3) |  | Диаметр после шлифовки, мм |
| `profileType` | varchar(100) |  | Профилировка |
| `surfaceRoughness` | numeric(10,3) |  | Шероховатость |
| `defectNotes` | text |  | Дефекты (Отметка о наличии дефектов) |
| `grindingDateTime` | timestamptz |  | Дата и время шлифовки |
| `assemblyCompletedAt` | timestamptz |  | Дата и время окончания сборки валка |
| `tonsSinceRegrind` | numeric(10,3) |  | Общая наработка, тонн |
| `productionStatus` | varchar(32) |  | Готовность |
| `operatorFullName` | text |  | ФИО оператора |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>ToolingInstallRemovLog</b></code> — Журнал установки/снятия оснастки <sub>(9 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор записи |
| `toolingNum` | text | NOT NULL | Номер оснастки |
| `equipmentCode` | varchar(64) | NOT NULL | Код агрегата/оборудования |
| `eventDateTime` | timestamptz | NOT NULL | Дата и время операции |
| `isInstall` | boolean | NOT NULL | Признак установки оснастки в агрегат |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid |  | Кто изменил |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>ToolingLocationJournal</b></code> — Журнал перемещения оснастки <sub>(7 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор записи |
| `toolingNum` | text | NOT NULL | Номер оснастки |
| `storageLocation` | varchar(255) |  | Место хранения |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>ToolingUsageJournal</b></code> — Журнал наработки оснастки <sub>(9 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор записи |
| `toolingNum` | text | NOT NULL | Номер оснастки |
| `equipmentCode` | varchar(64) | NOT NULL | Код агрегата/оборудования |
| `throughputPerOper` | numeric(10,3) |  | Наработка по операции, тонн |
| `throughputPerToollingSetup` | numeric(10,3) |  | Наработка после снятия валка, тонн |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid |  | Кто изменил |
| `updatedAt` | timestamptz |  | Изменено |

</details>

### Производство и операции

<details><summary><code><b>CoilsOnSection</b></code> — Рулоны на участке агрегата <sub>(6 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `sectionCode` | varchar(64) | **PK** NOT NULL | Код участка агрегата |
| `coilId` | varchar(32) | **PK** NOT NULL | Идентификатор рулона |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>CurrentOperationOnSection</b></code> — Текущая операция на участке <sub>(7 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор операции |
| `sectionCode` | varchar(64) | NOT NULL | Код участка агрегата |
| `operationName` | varchar(32) |  | Наименование операции |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>GoodsTotals</b></code> — Итоги выпуска продукции (смена) <sub>(10 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `monthYear` | varchar(8) | NOT NULL |  |
| `shop` | varchar(64) | NOT NULL |  |
| `nomenclature` | varchar(256) | NOT NULL | Номенклатура |
| `finishedTons` | numeric(15,3) | NOT NULL |  |
| `shippedTons` | numeric(15,3) | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>PerformanceOper</b></code> — Операция производства (мониторинг) <sub>(6 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `productionOperId` | bigint | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>PerformanceOperSeq</b></code> — Серия выполнения операции <sub>(11 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `performanceOperId` | bigint | FK→[PerformanceOper](#pulse-performanceoper) NOT NULL |  |
| `seqNum` | bigint | NOT NULL | Порядковый номер |
| `startDate` | timestamptz | NOT NULL | Начало (дата/время) |
| `endDate` | timestamptz | NOT NULL | Окончание (дата/время) |
| `duration` | bigint | NOT NULL |  |
| `equipmentCode` | varchar(64) |  | Код оборудования/агрегата |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>PerformanceOperSeqMaterial</b></code> — Материал серии операции <sub>(24 атр., 3 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `performanceOperSeqId` | bigint | FK→[PerformanceOperSeq](#pulse-performanceoperseq) NOT NULL |  |
| `pmdlMaterialCode` | varchar(64) | NOT NULL | Код материала (PMDL/ЕДИС) |
| `isMainMaterial` | boolean |  |  |
| `amountType` | varchar(32) | NOT NULL |  |
| `amount` | bigint |  |  |
| `factVal` | numeric(18,6) |  |  |
| `packVal` | numeric(18,6) |  |  |
| `factNet` | numeric(18,6) |  |  |
| `orderNumber` | text |  | Номер заказа |
| `orderPosition` | text |  |  |
| `steelMark` | varchar(32) |  | Марка стали |
| `thickness` | numeric(18,6) |  | Толщина |
| `width` | numeric(18,6) |  | Ширина |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |
| `avgLaneSpeed` | numeric(18,6) |  |  |
| `avgSpeedFact` | numeric(18,6) |  |  |
| `passCount` | bigint |  |  |
| `speedFact` | numeric(18,6) |  |  |
| `splitCoilsCount` | bigint |  |  |
| `unitId` | bigint |  |  |

</details>

<details><summary><code><b>SplitCoil</b></code> — Разрез рулона <sub>(8 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор записи |
| `workOperationId` | bigint | FK→[WorkOperation](#pulse-workoperation) NOT NULL | Идентификатор рабочей операции |
| `splitCoilId` | varchar(32) | NOT NULL | Идентификатор разделенного рулона |
| `measWeight` | double precision |  | Измеренный вес рулона |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>VshmDocument</b></code> — Документ ВШМ (журнал смены) <sub>(8 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `docNumber` | bigint | **PK** NOT NULL | Номер документа |
| `status` | varchar(32) | NOT NULL | Статус |
| `idFileStorage` | uuid | NOT NULL | Идентификатор документа в хранилище |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |
| `dateTimeCreateDoc` | timestamptz | NOT NULL | Дата и время создания |

</details>

<details><summary><code><b>VshmDocumentSpecification</b></code> — Позиция спецификации ВШМ <sub>(20 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `docSpecificationId` | bigint | **PK** NOT NULL | Идентификатор спецификации документа |
| `toolingNum` | text | NOT NULL | Номер оснастки |
| `vshmDocNum` | bigint | FK→[VshmDocument](#pulse-vshmdocument) NOT NULL | Номер документа |
| `setNumber` | varchar(50) |  | Номер комплекта |
| `preGrindingDiameter` | numeric(10,3) |  | Диаметр до шлифовки, мм |
| `postGrindingDiameter` | numeric(10,3) |  | Диаметр после шлифовки, мм |
| `profileType` | varchar(100) |  | Профилировка |
| `surfaceRoughness` | numeric(10,3) |  | Шероховатость |
| `defectNotes` | text |  | Дефекты (Отметка о наличии дефектов) |
| `grindingDateTime` | timestamptz |  | Дата и время шлифовки |
| `assemblyCompletedAt` | timestamptz |  | Дата и время окончания сборки валка |
| `operatorFullName` | text |  | ФИО оператора |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |
| `productionStatus` | varchar(32) |  | Готовность |
| `name` | text | NOT NULL | Наименование |
| `toolingType` | text | NOT NULL | Тип оснастки |
| `storageLocation` | text |  | Место хранения |

</details>

<details><summary><code><b>WorkOperation</b></code> — Рабочая операция (прокатка рулона) <sub>(12 атр., 5 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор рабочей операции |
| `start` | timestamptz | NOT NULL | Дата и время начала |
| `end` | timestamptz |  | Дата и время окончания |
| `duration` | double precision |  | Продолжительность |
| `equipmentCode` | varchar(64) | NOT NULL | Код оборудования |
| `coilId` | varchar(32) | NOT NULL | Идентификатор рулона |
| `measWeight` | double precision |  | Измеренный вес рулона |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |
| `workOperationTypeId` | bigint | NOT NULL | Идентификатор типа рабочей операции |

</details>

### Простаи и ППР

<details><summary><code><b>CraneFactDowntime</b></code> — Фактический простой крана <sub>(16 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `equipmentCode` | varchar(64) | NOT NULL | Код оборудования/агрегата |
| `cranePprDowntimeId` | bigint | FK→[CranePPRDowntime](#pulse-cranepprdowntime) |  |
| `startDt` | timestamptz | NOT NULL |  |
| `endDt` | timestamptz |  |  |
| `duration` | integer |  |  |
| `typeId` | bigint |  |  |
| `kindId` | bigint |  |  |
| `reasonCode` | varchar(64) |  |  |
| `groupId` | bigint |  |  |
| `note` | text |  |  |
| `editDeadline` | timestamptz |  |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>CranePPRDowntime</b></code> — Простой крана под ППР <sub>(11 атр., 3 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `equipmentCode` | varchar(64) | NOT NULL | Код оборудования/агрегата |
| `status` | varchar(32) | NOT NULL | Статус |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |
| `typeOfWork` | integer |  |  |
| `cranePlanPPRId` | bigint | FK→[CranePPRPlan](#pulse-cranepprplan) NOT NULL |  |
| `planedDowntimeDuration` | integer | NOT NULL |  |
| `startDate` | timestamptz | NOT NULL | Начало (дата/время) |

</details>

<details><summary><code><b>CranePPRJournal</b></code> — Журнал ППР кранов <sub>(10 атр., 3 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `cranePPRDowntimeId` | bigint | FK→[CranePPRDowntime](#pulse-cranepprdowntime) NOT NULL |  |
| `previousStatusId` | bigint | FK→[CranePPRJournal](#pulse-cranepprjournal) |  |
| `newStatus` | varchar(32) | NOT NULL |  |
| `initiator` | varchar(64) | NOT NULL |  |
| `initiatorType` | varchar(32) | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>CranePPRPlan</b></code> — План ППР кранов <sub>(13 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `num` | varchar(64) | NOT NULL | Номер |
| `title` | varchar(255) | NOT NULL |  |
| `startAt` | timestamptz | NOT NULL |  |
| `endAt` | timestamptz | NOT NULL |  |
| `version` | bigint | NOT NULL |  |
| `status` | varchar(32) | NOT NULL | Статус |
| `responsible` | varchar(64) | NOT NULL |  |
| `factDowntimeId` | bigint | FK→[CraneFactDowntime](#pulse-cranefactdowntime) |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>Downtime</b></code> — Факт простоя оборудования <sub>(24 атр., 3 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор простоя |
| `startDate` | timestamptz | NOT NULL | Дата и время начала |
| `endDate` | timestamptz |  | Дата и время окончания |
| `duration` | bigint |  | Продолжительность |
| `typeOfRecordCreation` | varchar(32) | NOT NULL | Создание записи |
| `equipmentCode` | varchar(64) | NOT NULL | Код оборудования |
| `sectionCode` | varchar(64) |  | Код участка агрегата |
| `typeId` | bigint |  | Идентификатор типа простоя |
| `kindId` | bigint |  | Идентификатор вида простоя |
| `reasonCode` | varchar(64) |  | Код причины простоя |
| `employeeId` | bigint |  | Идентификатор сотрудника |
| `note` | varchar(256) |  | Примечание |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |
| `crew` | varchar(10) |  | Бригада |
| `downtimeApcsId` | bigint | FK→[DowntimeAPCS](#pulse-downtimeapcs) | Идентификатор простоя из АСУ ТП |
| `isSplit` | boolean |  | Признак разделенного простоя |
| `plannedDowntimeId` | bigint | FK→[PlannedDowntime](#pulse-planneddowntime) | Идентификатор планируемого простоя |
| `classId` | bigint |  | Идентификатор типа простоя |
| `code` | text | NOT NULL | Код простоя |
| `serviceCode` | varchar(64) |  | Код службы |
| `editableUntil` | timestamptz |  | Дедлайн редактирования записи |

</details>

<details><summary><code><b>DowntimeAPCS</b></code> — Простой по данным АPCS <sub>(13 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор записи |
| `code` | varchar(256) | NOT NULL | Код простоя |
| `startDate` | timestamptz | NOT NULL | Дата и время начала |
| `endDate` | timestamptz |  | Дата и время окончания |
| `duration` | bigint |  | Продолжительность |
| `equipmentCode` | varchar(64) | NOT NULL | Код оборудования |
| `crew` | varchar(10) |  | Бригада |
| `note` | varchar(256) |  | Примечание |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |
| `reasonCode` | varchar(64) |  | Код причины простоя |

</details>

<details><summary><code><b>PlannedDowntime</b></code> — Плановый простой <sub>(19 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор планируемого простоя |
| `code` | varchar(256) | NOT NULL | Код простоя |
| `startDate` | timestamptz | NOT NULL | Дата и время начала |
| `endDate` | timestamptz |  | Дата и время окончания |
| `duration` | bigint |  | Продолжительность |
| `equipmentCode` | varchar(64) | NOT NULL | Код оборудования |
| `sectionCode` | varchar(64) |  | Код участка агрегата |
| `typeId` | bigint |  | Идентификатор типа простоя |
| `kindId` | bigint |  | Идентификатор вида простоя |
| `classId` | bigint |  | Идентификатор типа простоя |
| `reasonCode` | varchar(64) |  | Код причины простоя |
| `serviceCode` | varchar(64) |  | Код службы |
| `note` | varchar(256) |  | Примечание |
| `isImportedData` | boolean | NOT NULL | Признак импортируемых данных |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |
| `editableUntil` | timestamptz |  | Дедлайн редактирования записи |

</details>

### Служебное

<details><summary><code><b>FileInfo</b></code> — Файл (вложение) <sub>(11 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `fileName` | text | NOT NULL | Имя файла |
| `size` | bigint | NOT NULL | Размер файла |
| `mimeType` | text | NOT NULL | MIME-тип |
| `bucketName` | text | NOT NULL | Имя корзины |
| `tag` | text | NOT NULL | Тэг |
| `objectName` | text | NOT NULL | Имя объекта в корзине |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |
| `id` | uuid | **PK** NOT NULL | Идентификатор |

</details>

## Качество (qual) (`qual`) — 27 сущностей

### Единицы и операции качества

<details><summary><code><b>QualOper</b></code> — Операция контроля качества <sub>(22 атр., 4 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `shopCode` | varchar(64) | NOT NULL | Код цеха |
| `pmdlOperCode` | varchar(128) | NOT NULL | Код операции (PMDL) |
| `operId` | bigint | NOT NULL |  |
| `operName` | varchar(256) |  |  |
| `operType` | varchar(32) | NOT NULL |  |
| `pmdlEquipmentCode` | varchar(64) |  | Код оборудования (PMDL) |
| `equipmentName` | varchar(256) |  |  |
| `equipmentMode` | varchar(64) |  |  |
| `equipmentNum` | integer |  | Номер оборудования |
| `acceptDate` | timestamptz | NOT NULL |  |
| `dateSt` | timestamptz | NOT NULL |  |
| `dateFn` | timestamptz | NOT NULL |  |
| `duration` | integer | NOT NULL |  |
| `shift` | integer |  | Номер смены |
| `note` | varchar(500) |  |  |
| `userId` | varchar(256) | NOT NULL |  |
| `isActive` | boolean | NOT NULL |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>QualUnit</b></code> — Единица качества (рулон в контуре УК) <sub>(29 атр., 12 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `shopCode` | varchar(64) | NOT NULL | Код цеха |
| `unitId` | bigint | NOT NULL |  |
| `opProdId` | bigint | FK→[QualOper](#qual-qualoper) NOT NULL |  |
| `opIngrId` | bigint | FK→[QualOper](#qual-qualoper) |  |
| `rollNum` | text | NOT NULL | Номер рулона |
| `qualUnitBatchId` | bigint | FK→[QualUnitBatch](#qual-qualunitbatch) |  |
| `pmdlMaterialCode` | varchar(64) | NOT NULL | Код материала (PMDL/ЕДИС) |
| `supplierQualCertNum` | text |  |  |
| `steelMark` | varchar(32) | NOT NULL | Марка стали |
| `meltNumber` | varchar(64) | NOT NULL |  |
| `rollingBatchNum` | varchar(64) | NOT NULL |  |
| `supplyBatchNum` | varchar(64) |  |  |
| `ndProduct` | varchar(128) |  |  |
| `thickness` | numeric(18,6) |  | Толщина |
| `productionOrderNum` | varchar(64) |  | Номер производственного заказа |
| `productionOrderPos` | varchar(32) |  |  |
| `customerOrderNum` | varchar(64) |  | Номер заказа клиента |
| `customerOrderPos` | varchar(32) |  |  |
| `specAdditionalReq` | varchar(500) |  |  |
| `isActive` | boolean | NOT NULL |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `updatedAt` | timestamptz |  | Изменено |
| `pmdlZoneCode` | varchar(64) | NOT NULL |  |
| `qual` | varchar(128) |  |  |
| `width` | numeric(18,6) |  | Ширина |
| `isTechDeviation` | boolean | NOT NULL |  |

</details>

<details><summary><code><b>QualUnitAttr</b></code> — Атрибут единицы качества <sub>(13 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `qualUnitId` | bigint | FK→[QualUnit](#qual-qualunit) NOT NULL |  |
| `pmdlGlobalAttrCode` | varchar(64) | NOT NULL |  |
| `valS` | text |  |  |
| `valI` | bigint |  |  |
| `valF` | numeric |  |  |
| `valT` | timestamptz |  |  |
| `valD` | timestamptz |  |  |
| `valB` | boolean |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>QualUnitBatch</b></code> — Партия единиц качества <sub>(14 атр., 3 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `shopCode` | varchar(64) | NOT NULL | Код цеха |
| `pmdlMaterialCode` | varchar(64) | NOT NULL | Код материала (PMDL/ЕДИС) |
| `supplierQualCertNum` | text |  |  |
| `steelMark` | varchar(32) | NOT NULL | Марка стали |
| `meltNumber` | varchar(64) | NOT NULL |  |
| `rollingBatchNum` | varchar(64) | NOT NULL |  |
| `supplyBatchNum` | varchar(64) |  |  |
| `ndProduct` | varchar(128) | NOT NULL |  |
| `thickness` | numeric(18,6) | NOT NULL | Толщина |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `updatedAt` | timestamptz |  | Изменено |

</details>

### Контроль качества (УК)

<details><summary><code><b>ControlUnit</b></code> — Юнит контроля качества (УК) <sub>(61 атр., 3 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `qualUnitId` | bigint | FK→[QualUnit](#qual-qualunit) NOT NULL |  |
| `controlDateTime` | timestamptz |  |  |
| `controlStatus` | varchar(32) | NOT NULL |  |
| `controlTypeCode` | varchar(256) | NOT NULL |  |
| `shift` | integer |  | Номер смены |
| `crew` | varchar(256) |  | Бригада |
| `controlUserId` | varchar(256) |  |  |
| `storagePlace` | varchar(256) |  |  |
| `releaseBatchNumber` | varchar(256) |  |  |
| `width` | numeric(8,2) |  | Ширина |
| `thickness` | numeric(8,2) |  | Толщина |
| `packagingType` | varchar(256) |  |  |
| `edge25mmLeft` | numeric(8,2) |  |  |
| `edge40mmLeft` | numeric(8,2) |  |  |
| `center150mmLeft` | numeric(8,2) |  |  |
| `centerStrip` | numeric(8,2) |  |  |
| `center150mmRight` | numeric(8,2) |  |  |
| `edge40mmRight` | numeric(8,2) |  |  |
| `edge25mmRight` | numeric(8,2) |  |  |
| `rollDiameter` | numeric(8,2) |  |  |
| `edgeQuality` | varchar(32) |  |  |
| `surfaceGroupForGp` | varchar(256) |  |  |
| `packagingQualityDeviation` | boolean |  |  |
| `corrected` | boolean |  |  |
| `productStatusCode` | varchar(32) | NOT NULL |  |
| `ctcQuality` | varchar(32) | NOT NULL |  |
| `reworkRecommendations` | varchar(1024) |  |  |
| `note` | varchar(1024) |  |  |
| `breakCount` | integer |  |  |
| `breakReason` | varchar(512) |  |  |
| `breakSample` | boolean |  |  |
| `transferPossible` | boolean |  |  |
| `completedActions` | varchar(1024) |  |  |
| `certificationChange` | boolean |  |  |
| `chemicalAnalysis` | boolean |  |  |
| `mechanicalTests` | boolean |  |  |
| `testResults` | boolean |  |  |
| `surfaceQuality` | boolean |  |  |
| `markingPackaging` | boolean |  |  |
| `sampling` | boolean |  |  |
| `primaryAct` | varchar(512) |  |  |
| `dec` | varchar(512) |  |  |
| `opiAct` | varchar(512) |  |  |
| `protocolNumber` | varchar(256) |  |  |
| `isLast` | boolean | NOT NULL |  |
| `seqNum` | bigint | NOT NULL | Порядковый номер |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `approveDate` | timestamptz |  |  |
| `approveUserId` | varchar(256) |  |  |
| `coilingQuality` | boolean |  |  |
| `edgeQualityBool` | boolean |  |  |
| `surfaceQualityBool` | boolean |  |  |
| `isWithAttest` | boolean | NOT NULL |  |
| `qualityCertificate` | varchar(256) |  |  |
| `specificationPackSheetNumber` | varchar(256) |  |  |
| `supplier` | varchar(256) |  |  |
| `supplyVolume` | varchar(256) |  |  |

</details>

<details><summary><code><b>ControlUnitDefect</b></code> — Дефект при контроле <sub>(20 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `controlUnitId` | bigint | FK→[ControlUnit](#qual-controlunit) NOT NULL |  |
| `defectClassCode` | varchar(64) |  |  |
| `defectTypeCode` | varchar(256) | NOT NULL |  |
| `description` | varchar(1024) |  |  |
| `defectPositionCode` | varchar(64) |  |  |
| `surface` | varchar(256) |  |  |
| `edge` | varchar(256) |  |  |
| `distanceFromEdge` | numeric(15,3) |  |  |
| `distanceFromRollStart` | numeric(15,3) |  |  |
| `defectLength` | numeric(15,3) |  |  |
| `defectDepth` | numeric(15,3) |  |  |
| `telescopicity` | numeric(15,3) |  |  |
| `defectExpressionDegreeCode` | varchar(64) |  |  |
| `defectResponsibleCode` | varchar(64) |  |  |
| `note` | varchar(1024) |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>UnitAttest</b></code> — Аттестация ЕДИ (перемаркировка) <sub>(27 атр., 5 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `qualUnitId` | bigint | FK→[QualUnit](#qual-qualunit) NOT NULL |  |
| `sampleId` | bigint | FK→[Sample](#qual-sample) |  |
| `controlUnitId` | bigint | FK→[ControlUnit](#qual-controlunit) NOT NULL |  |
| `attestStartDate` | timestamptz | NOT NULL |  |
| `attestDate` | timestamptz | NOT NULL |  |
| `isLast` | boolean | NOT NULL |  |
| `seqNum` | bigint | NOT NULL | Порядковый номер |
| `comment` | varchar(512) |  |  |
| `attResult` | varchar(32) | NOT NULL |  |
| `attUser` | text | NOT NULL |  |
| `steelMark` | varchar(32) | NOT NULL | Марка стали |
| `supplyBatchNum` | varchar(64) |  |  |
| `ndProduct` | varchar(128) |  |  |
| `productionOrderNum` | varchar(64) |  | Номер производственного заказа |
| `productionOrderPos` | varchar(32) |  |  |
| `customerOrderNum` | varchar(64) |  | Номер заказа клиента |
| `customerOrderPos` | varchar(32) |  |  |
| `specAdditionalReq` | varchar(500) |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `reassignmentDocStatusId` | bigint |  |  |
| `productStatusCode` | varchar(32) |  |  |
| `customerOrderNumNew` | varchar(64) |  |  |
| `customerOrderPosNew` | varchar(32) |  |  |

</details>

### Лаборатория: пробы и требования

<details><summary><code><b>Instruction</b></code> — Инструкция (методика) <sub>(10 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `fileId` | uuid | NOT NULL |  |
| `title` | varchar(128) | NOT NULL |  |
| `responsible` | varchar(256) | NOT NULL |  |
| `isActual` | boolean | NOT NULL |  |
| `note` | varchar(256) |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>Req</b></code> — Заявка/требование на испытания (задание лаборатории) <sub>(17 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `num` | varchar(40) | NOT NULL | Номер |
| `reqCreateAt` | timestamptz | NOT NULL |  |
| `shift` | bigint | NOT NULL | Номер смены |
| `crew` | varchar(256) | NOT NULL | Бригада |
| `shopCode` | varchar(64) | NOT NULL | Код цеха |
| `controllerId` | varchar(256) | NOT NULL |  |
| `suliSendAt` | timestamptz |  |  |
| `priority` | varchar(32) | NOT NULL |  |
| `status` | varchar(32) | NOT NULL | Статус |
| `note` | varchar(1024) |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `reqSeqNum` | bigint | NOT NULL |  |
| `reqYear` | bigint | NOT NULL |  |

</details>

<details><summary><code><b>ReqTest</b></code> — Испытание требования <sub>(11 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `groupId` | bigint | FK→[ReqTestGroup](#qual-reqtestgroup) NOT NULL |  |
| `testCode` | varchar(32) | NOT NULL |  |
| `normMin` | numeric(18,6) |  |  |
| `normMax` | numeric(18,6) |  |  |
| `nomVal` | text |  |  |
| `note` | varchar(1024) |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>ReqTestGroup</b></code> — Группа испытаний <sub>(12 атр., 3 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `reqId` | bigint | FK→[Req](#qual-req) NOT NULL |  |
| `sampleId` | bigint | FK→[Sample](#qual-sample) |  |
| `testTypeCode` | varchar(50) | NOT NULL |  |
| `samplesCount` | bigint | NOT NULL |  |
| `longAxisPosition` | varchar(32) | NOT NULL |  |
| `temperature` | varchar(16) |  |  |
| `bendAngle` | bigint |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>ReqTestResult</b></code> — Результат испытания <sub>(21 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `reqTestId` | bigint | FK→[ReqTest](#qual-reqtest) NOT NULL |  |
| `samplePartId` | bigint | FK→[SamplePart](#qual-samplepart) NOT NULL |  |
| `testResult` | varchar(128) |  |  |
| `getTestAt` | timestamptz |  |  |
| `statusTest` | varchar(32) | NOT NULL |  |
| `laboratory` | varchar(256) |  |  |
| `conclusionTcc` | varchar(32) |  |  |
| `dateConclusionTcc` | timestamptz |  |  |
| `ctkController` | varchar(256) |  |  |
| `ctkNum` | varchar(255) |  |  |
| `resultSource` | varchar(32) |  |  |
| `note` | varchar(1024) |  |  |
| `isLast` | boolean | NOT NULL |  |
| `seqNum` | bigint | NOT NULL | Порядковый номер |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `laboratorianFIO` | varchar(256) |  |  |
| `testNum` | bigint | NOT NULL |  |

</details>

<details><summary><code><b>Sample</b></code> — Проба <sub>(26 атр., 6 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `reqId` | bigint | FK→[Req](#qual-req) |  |
| `sampleNum` | varchar(64) | NOT NULL |  |
| `sampleSeqNum` | bigint | NOT NULL |  |
| `sampleYear` | bigint | NOT NULL |  |
| `sampleCreateAt` | timestamptz | NOT NULL |  |
| `createUserId` | varchar(256) | NOT NULL |  |
| `sampleType` | varchar(64) | NOT NULL |  |
| `samplingLocation` | text | NOT NULL |  |
| `qualUnitBatchId` | bigint | FK→[QualUnitBatch](#qual-qualunitbatch) |  |
| `shiftPosId` | bigint |  |  |
| `samplingAt` | timestamptz |  |  |
| `isRepeat` | boolean | NOT NULL |  |
| `status` | varchar(32) | NOT NULL | Статус |
| `suliSendAt` | timestamptz |  |  |
| `suliStatus` | varchar(32) |  |  |
| `note` | varchar(1024) |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `updatedAt` | timestamptz |  | Изменено |
| `shopCode` | text | NOT NULL | Код цеха |
| `sampleAcceptedAt` | timestamptz |  |  |
| `sampleCancelledAt` | timestamptz |  |  |
| `qualUnitId` | bigint | FK→[QualUnit](#qual-qualunit) |  |
| `scopeType` | varchar(32) | NOT NULL |  |

</details>

<details><summary><code><b>SamplePart</b></code> — Часть пробы <sub>(8 атр., 3 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `sampleId` | bigint | FK→[Sample](#qual-sample) NOT NULL |  |
| `qualUnitId` | bigint | FK→[QualUnit](#qual-qualunit) |  |
| `samplePartType` | varchar(32) | NOT NULL |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `updatedAt` | timestamptz |  | Изменено |

</details>

### Сертификаты качества

<details><summary><code><b>Cert</b></code> — Сертификат качества <sub>(42 атр., 12 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `templateType` | varchar(32) | NOT NULL |  |
| `packagingListId` | bigint | NOT NULL |  |
| `packagingListNum` | varchar(64) | NOT NULL |  |
| `signedScanId` | uuid |  |  |
| `parentCertId` | bigint | FK→[Cert](#qual-cert) |  |
| `certificateNumberClear` | varchar(64) | NOT NULL |  |
| `certificateNumber` | varchar(64) | NOT NULL |  |
| `ver` | integer | NOT NULL |  |
| `isLast` | boolean | NOT NULL |  |
| `status` | varchar(32) | NOT NULL | Статус |
| `certDate` | timestamptz | NOT NULL |  |
| `shift` | integer | NOT NULL | Номер смены |
| `brigade` | varchar(256) | NOT NULL |  |
| `dinEnType` | varchar(32) | NOT NULL |  |
| `productionOrderNumber` | varchar(64) |  | Номер производственного заказа |
| `productionOrderPosition` | varchar(64) |  |  |
| `customerOrderNumber` | varchar(64) |  | Номер заказа клиента |
| `customerPositionNumber` | varchar(64) |  |  |
| `customerDate` | timestamptz |  |  |
| `transportType` | varchar(128) |  |  |
| `transportNumber` | varchar(64) |  |  |
| `specificationNumber` | varchar(64) |  |  |
| `specificationDate` | timestamptz |  |  |
| `contractNumber` | varchar(64) |  |  |
| `contractDate` | timestamptz |  |  |
| `consignee` | varchar(512) |  |  |
| `productName` | varchar(512) |  |  |
| `nd` | varchar(256) |  |  |
| `steelGrade` | varchar(128) |  |  |
| `supplyState` | varchar(256) |  |  |
| `productMarking` | varchar(512) |  |  |
| `comment` | varchar(256) |  |  |
| `additionalRequirements` | varchar(512) |  |  |
| `controllerId` | varchar(256) |  |  |
| `shippingOrderNumber` | varchar(64) |  | Номер наряда на отгрузку |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `signedScanTitle` | varchar(128) |  |  |
| `remarkNote` | varchar(256) |  |  |

</details>

<details><summary><code><b>CertAdditionalRequirement</b></code> — Доп. требование сертификата <sub>(8 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `certId` | bigint | FK→[Cert](#qual-cert) NOT NULL |  |
| `controlType` | varchar(256) | NOT NULL |  |
| `results` | varchar(256) |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>CertChem</b></code> — Химия в сертификате <sub>(7 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `certId` | bigint | FK→[Cert](#qual-cert) NOT NULL |  |
| `meltNumber` | varchar(64) | NOT NULL |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>CertHistory</b></code> — История сертификата <sub>(10 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `certId` | bigint | FK→[Cert](#qual-cert) NOT NULL |  |
| `status` | varchar(32) | NOT NULL | Статус |
| `statusChangeDateTime` | timestamptz | NOT NULL |  |
| `executorId` | varchar(256) |  |  |
| `comment` | varchar(256) |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>CertMech</b></code> — Мех. свойства в сертификате <sub>(14 атр., 3 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `certId` | bigint | FK→[Cert](#qual-cert) NOT NULL |  |
| `meltNumber` | varchar(64) |  |  |
| `batchNumber` | varchar(64) |  |  |
| `rollNumber` | varchar(64) |  | Номер рулона |
| `samplingLocation` | text |  |  |
| `longAxisPosition` | varchar(32) |  |  |
| `sampleType` | varchar(64) |  |  |
| `temperature` | varchar(16) |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `certPosId` | bigint | FK→[CertPos](#qual-certpos) NOT NULL |  |

</details>

<details><summary><code><b>CertPos</b></code> — Позиция сертификата (рулон/партия) <sub>(24 атр., 3 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `certId` | bigint | FK→[Cert](#qual-cert) NOT NULL |  |
| `packingListPosId` | bigint | NOT NULL |  |
| `unitId` | bigint |  |  |
| `meltNumber` | varchar(64) |  |  |
| `batchNumber` | varchar(64) |  |  |
| `rollNumber` | varchar(64) | NOT NULL | Номер рулона |
| `edgeCharacteristics` | varchar(128) |  |  |
| `surfaceGroup` | varchar(128) |  |  |
| `thicknessAccuracyClass` | varchar(64) |  |  |
| `thickness` | numeric(12,3) |  | Толщина |
| `widthAccuracyClass` | varchar(64) |  |  |
| `width` | numeric(12,3) |  | Ширина |
| `lengthAccuracyClass` | varchar(64) |  |  |
| `length` | numeric(12,3) |  |  |
| `netWeight` | numeric(12,3) |  | Вес нетто |
| `grossWeight` | numeric(12,3) |  | Вес брутто |
| `grossWeight2` | numeric(12,3) |  |  |
| `quantity` | integer |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `unitAttestId` | bigint | FK→[UnitAttest](#qual-unitattest) |  |

</details>

<details><summary><code><b>CertTest</b></code> — Испытания сертификата <sub>(14 атр., 3 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `certId` | bigint | FK→[Cert](#qual-cert) NOT NULL |  |
| `chemId` | bigint | FK→[CertChem](#qual-certchem) |  |
| `mechId` | bigint | FK→[CertMech](#qual-certmech) |  |
| `name` | varchar(256) | NOT NULL |  |
| `uomShortName` | varchar(64) |  |  |
| `value` | varchar(512) |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `nameEng` | varchar(256) |  |  |
| `uomShortNameEng` | varchar(64) |  |  |
| `samplePartType` | varchar(32) |  |  |

</details>

### Служебное

<details><summary><code><b>FileInfo</b></code> — Файл (вложение) <sub>(15 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | uuid | **PK** NOT NULL | Идентификатор записи |
| `fileName` | text | NOT NULL | Имя файла |
| `size` | bigint | NOT NULL | Размер файла |
| `mimeType` | text | NOT NULL | MIME-тип |
| `bucketName` | text | NOT NULL | Имя корзины |
| `tag` | text | NOT NULL | Тэг |
| `objectName` | text | NOT NULL | Имя объекта в корзине |
| `exId` | text |  | Идентификатор записи из внешней системы |
| `isDeleted` | boolean | NOT NULL | Признак удаления файла |
| `exDocId` | text |  | Внешний идентификатор документа. Заполняется для интеграционного потока ТСД на ТМЦ |
| `docId` | bigint |  | Идентификатор внутреннего документа в СУПП |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>XTranLog</b></code> — Журнал распределённых транзакций <sub>(6 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `tableName` | varchar(32) | NOT NULL |  |
| `tableRecordId` | bigint | NOT NULL |  |
| `xTranId` | bigint | NOT NULL |  |
| `xTranType` | varchar(32) | NOT NULL |  |
| `data` | text |  | Данные о записи в формате json |

</details>

### Технологические протоколы

<details><summary><code><b>TechnologicalPeriod</b></code> — Технологический период <sub>(9 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `technologicalProtocolId` | bigint | FK→[TechnologicalProtocol](#qual-technologicalprotocol) NOT NULL |  |
| `name` | varchar(256) | NOT NULL |  |
| `isMain` | boolean | NOT NULL |  |
| `seqNum` | bigint | NOT NULL | Порядковый номер |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>TechnologicalProtocol</b></code> — Технологический протокол <sub>(21 атр., 6 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `telegramId` | varchar(36) |  |  |
| `protocolCode` | varchar(128) | NOT NULL |  |
| `qualOperId` | bigint | FK→[QualOper](#qual-qualoper) NOT NULL |  |
| `qualUnitId` | bigint | FK→[QualUnit](#qual-qualunit) NOT NULL |  |
| `coilId` | varchar(42) |  | Идентификатор рулона |
| `redactionNum` | bigint | NOT NULL |  |
| `protocolDate` | timestamptz | NOT NULL |  |
| `dataSource` | varchar(32) | NOT NULL |  |
| `chargeNumber` | varchar(50) |  |  |
| `techMode` | varchar(200) |  |  |
| `processingStartDate` | timestamptz | NOT NULL |  |
| `processingEndDate` | timestamptz | NOT NULL |  |
| `status` | varchar(32) | NOT NULL | Статус |
| `operatorNotes` | varchar(500) |  |  |
| `ctlNotes` | varchar(500) |  |  |
| `comment` | varchar(500) |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>TechnologicalProtocolChangeLog</b></code> — Изменения техпротокола <sub>(10 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `technologicalProtocolId` | bigint | FK→[TechnologicalProtocol](#qual-technologicalprotocol) NOT NULL |  |
| `protocolStatus` | varchar(32) | NOT NULL |  |
| `statusChangeDt` | timestamptz | NOT NULL |  |
| `executor` | varchar(256) | NOT NULL |  |
| `comment` | varchar(500) |  |  |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |

</details>

<details><summary><code><b>TechnologicalProtocolParameter</b></code> — Параметр техпротокола <sub>(23 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `technologicalProtocolId` | bigint | FK→[TechnologicalProtocol](#qual-technologicalprotocol) NOT NULL |  |
| `technologicalPeriodId` | bigint | FK→[TechnologicalPeriod](#qual-technologicalperiod) NOT NULL |  |
| `parameterCode` | varchar(32) | NOT NULL |  |
| `minNormValue` | varchar(512) |  |  |
| `avgNormValue` | varchar(512) |  |  |
| `maxNormValue` | varchar(512) |  |  |
| `minFactValue` | varchar(512) |  |  |
| `avgFactValue` | varchar(512) |  |  |
| `maxFactValue` | varchar(512) |  |  |
| `state` | varchar(32) | NOT NULL | Состояние |
| `createdBy` | varchar(256) | NOT NULL | Кто создал |
| `updatedBy` | varchar(256) |  | Кто изменил |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedAt` | timestamptz |  | Изменено |
| `criticalMessage` | varchar(512) |  |  |
| `warningMassage` | varchar(512) |  |  |
| `subMaxNormValue` | varchar(512) |  |  |
| `subMinNormValue` | varchar(512) |  |  |
| `parameterType` | varchar(32) | NOT NULL |  |
| `stateAvgFact` | varchar(32) | NOT NULL |  |
| `stateMaxFact` | varchar(32) | NOT NULL |  |
| `stateMinFact` | varchar(32) | NOT NULL |  |

</details>

## Графикование (schedule) (`schedule`) — 42 сущностей

### Заказы

<details><summary><code><b>CustomerOrder</b></code> — Заказ клиента (ERP) <sub>(21 атр., 3 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |
| `erpOrderId` | varchar(36) |  |  |
| `status` | varchar(32) | NOT NULL | Статус |
| `contractDate` | timestamptz | NOT NULL |  |
| `contractNum` | varchar(11) | NOT NULL |  |
| `counterpartyName` | varchar(100) |  |  |
| `counterpartyUid` | varchar(36) |  |  |
| `deliveryTimeTo` | timestamptz |  |  |
| `noPartialShipments` | boolean |  |  |
| `erpOrderDate` | timestamptz | NOT NULL |  |
| `erpOrderNum` | varchar(11) | NOT NULL |  |
| `shipmentType` | varchar(30) |  |  |
| `specialTransportConditions` | boolean |  |  |
| `specialTransportConditionsDescription` | varchar(1000) |  |  |
| `deliveryTimeFrom` | timestamptz |  |  |
| `isDeleted` | boolean |  |  |
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `isEditPositions` | boolean | NOT NULL |  |

</details>

<details><summary><code><b>CustomerOrderItem</b></code> — Позиция заказа клиента <sub>(29 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `nomenclatureUid` | varchar(36) | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |
| `orderClientId` | bigint | FK→[CustomerOrder](#schedule-customerorder) NOT NULL |  |
| `additionalRequirements` | varchar(1000) |  |  |
| `cancellationReason` | varchar(1000) |  |  |
| `characteristicName` | varchar(150) | NOT NULL |  |
| `characteristicUid` | varchar(36) | NOT NULL |  |
| `coilWeightLowerBound` | numeric(10,3) | NOT NULL |  |
| `coilWeightUpperBound` | numeric(10,3) | NOT NULL |  |
| `dateShipment` | timestamptz | NOT NULL |  |
| `hasInterlayerWindingPaper` | boolean | NOT NULL |  |
| `isCancellation` | boolean | NOT NULL |  |
| `loadingAndDeliveryTerms` | varchar(1000) |  |  |
| `nomenclatureName` | varchar(100) | NOT NULL |  |
| `numberPositionBySpecification` | varchar(4) | NOT NULL |  |
| `packageQuantity` | numeric(15,3) |  |  |
| `productionDate` | timestamptz | NOT NULL |  |
| `quantity` | numeric(15,3) | NOT NULL |  |
| `rollingAccuracyClass` | text | NOT NULL |  |
| `storageName` | varchar(100) | NOT NULL |  |
| `storageUid` | varchar(36) | NOT NULL |  |
| `thicknessToleranceLowerBound` | numeric(10,3) | NOT NULL |  |
| `thicknessToleranceUpperBound` | numeric(10,3) | NOT NULL |  |
| `toleranceLowerBound` | integer | NOT NULL |  |
| `toleranceUpperBound` | integer | NOT NULL |  |

</details>

<details><summary><code><b>OrderClient</b></code> — Заказ клиента (внутр.) <sub>(21 атр., 4 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `orderUID` | varchar(36) | NOT NULL |  |
| `deliveryTimeTo` | timestamptz |  |  |
| `orderNumber` | varchar(11) | NOT NULL | Номер заказа |
| `deliveryTimeFrom` | timestamptz |  |  |
| `status` | varchar(100) | NOT NULL | Статус |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid |  | Кто изменил |
| `updatedAt` | timestamptz |  | Изменено |
| `contractDate` | timestamptz | NOT NULL |  |
| `contractNumber` | varchar(11) | NOT NULL |  |
| `counterpartyName` | varchar(100) | NOT NULL |  |
| `counterpartyUID` | varchar(36) | NOT NULL |  |
| `isCancellation` | boolean | NOT NULL |  |
| `isEditPositions` | boolean | NOT NULL |  |
| `noPartialShipment` | boolean | NOT NULL |  |
| `orderDate` | timestamptz | NOT NULL |  |
| `shipmentType` | varchar(30) | NOT NULL |  |
| `specialTransportConditions` | boolean | NOT NULL |  |
| `specialTransportConditionsDescription` | varchar(1000) |  |  |

</details>

<details><summary><code><b>OrderClientProduct</b></code> — Продукция заказа клиента <sub>(31 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `orderClientId` | bigint | FK→[OrderClient](#schedule-orderclient) NOT NULL |  |
| `numberPositionBySpecification` | varchar(256) |  |  |
| `dateShipment` | timestamptz |  |  |
| `nomenclatureId` | bigint | NOT NULL |  |
| `characteristicId` | bigint |  |  |
| `availabilityWindingPaper` | boolean |  |  |
| `tolThickMin` | numeric(5,3) |  |  |
| `tolThickMax` | numeric(5,3) |  |  |
| `coilWeightMin` | numeric(18,6) |  |  |
| `coilWeightMax` | numeric(18,6) |  |  |
| `additionalRequirements` | varchar(256) |  |  |
| `toleranceMin` | numeric(5,2) |  |  |
| `toleranceMax` | numeric(5,2) |  |  |
| `conditionLoadingAndUnloading` | varchar(256) |  |  |
| `wrapper` | varchar(256) |  |  |
| `quantityWrappers` | numeric(18,6) |  |  |
| `quantityInUoM` | numeric(18,6) |  |  |
| `isCancellation` | boolean | NOT NULL |  |
| `cancellationReason` | varchar(256) |  |  |
| `storageId` | bigint |  |  |
| `deliveryTimeInDay` | bigint |  |  |
| `variantProvision` | varchar(256) |  |  |
| `seria` | varchar(256) |  |  |
| `divisionId` | bigint |  |  |
| `removeReserveDate` | timestamptz |  |  |
| `reservationStatus` | varchar(512) |  |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>OrderProduction</b></code> — Производственный заказ <sub>(15 атр., 5 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `orderUID` | varchar(36) | NOT NULL |  |
| `orderNumber` | varchar(11) | NOT NULL | Номер заказа |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid |  | Кто изменил |
| `updatedAt` | timestamptz |  | Изменено |
| `customerOrderId` | bigint | FK→[CustomerOrder](#schedule-customerorder) |  |
| `orderDate` | timestamptz | NOT NULL |  |
| `orderName` | varchar(100) | NOT NULL |  |
| `sourceOrderDate` | timestamptz | NOT NULL |  |
| `sourceOrderName` | varchar(100) | NOT NULL |  |
| `sourceOrderNumber` | varchar(11) | NOT NULL |  |
| `sourceOrderType` | varchar(150) | NOT NULL |  |
| `sourceOrderUID` | varchar(36) | NOT NULL |  |

</details>

<details><summary><code><b>OrderProductionProduct</b></code> — Продукция производственного заказа <sub>(28 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `orderProductionId` | bigint | FK→[OrderProduction](#schedule-orderproduction) NOT NULL |  |
| `numberPositionBySpecification` | varchar(4) |  |  |
| `nomenclatureId` | bigint | NOT NULL |  |
| `characteristicId` | bigint |  |  |
| `availabilityWindingPaper` | boolean |  |  |
| `tolThickMin` | numeric(5,3) |  |  |
| `tolThickMax` | numeric(5,3) |  |  |
| `coilWeightMin` | numeric(18,6) |  |  |
| `coilWeightMax` | numeric(18,6) |  |  |
| `additionalRequirements` | varchar(512) |  |  |
| `toleranceMin` | numeric(5,2) |  |  |
| `toleranceMax` | numeric(5,2) |  |  |
| `conditionLoadingAndUnloading` | varchar(256) |  |  |
| `wrapper` | varchar(256) |  |  |
| `quantityWrappers` | numeric(18,6) |  |  |
| `quantityInUoM` | numeric(18,6) |  |  |
| `specification` | varchar(512) |  |  |
| `storageId` | bigint |  |  |
| `divisionReceiverId` | bigint |  |  |
| `purpose` | varchar(256) |  |  |
| `dateRequirement` | timestamptz |  |  |
| `isCancellation` | boolean |  |  |
| `cancellationReason` | varchar(512) |  |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>OrderProductionStage</b></code> — Стадия производственного заказа <sub>(18 атр., 5 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `orderProductionId` | bigint | FK→[OrderProduction](#schedule-orderproduction) NOT NULL |  |
| `stageUID` | varchar(36) | NOT NULL |  |
| `isCancellation` | boolean | NOT NULL |  |
| `registrationDate` | timestamptz | NOT NULL |  |
| `documentNumber` | varchar(20) | NOT NULL |  |
| `purposeUID` | varchar(36) | NOT NULL |  |
| `stageName` | varchar(100) | NOT NULL |  |
| `divisionUID` | varchar(36) | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid |  | Кто изменил |
| `updatedAt` | timestamptz |  | Изменено |
| `comment` | varchar(500) |  |  |
| `divisionName` | varchar(100) | NOT NULL |  |
| `purposeName` | varchar(150) | NOT NULL |  |
| `responsibleFullName` | varchar(100) |  |  |
| `stagePresentation` | varchar(100) | NOT NULL |  |

</details>

<details><summary><code><b>OutputMaterial</b></code> — Выходной материал стадии <sub>(25 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `orderProductionStageId` | bigint | FK→[OrderProductionStage](#schedule-orderproductionstage) NOT NULL |  |
| `numberPositionBySpecification` | varchar(4) | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |
| `additionalRequirements` | varchar(512) |  |  |
| `amount` | numeric(15,3) |  |  |
| `availabilityWindingPaper` | boolean |  |  |
| `characteristicId` | varchar(36) |  |  |
| `coilWeightMax` | numeric(15,3) |  |  |
| `coilWeightMin` | numeric(15,3) |  |  |
| `conditionLoadingAndUnloading` | varchar(256) |  |  |
| `divisionId` | bigint |  |  |
| `divisionReceiverId` | bigint |  |  |
| `nomenclatureId` | varchar(36) | NOT NULL |  |
| `productionDate` | timestamptz |  |  |
| `purposeUid` | varchar(64) |  |  |
| `seria` | varchar(64) |  |  |
| `tolThickMax` | numeric(15,3) |  |  |
| `tolThickMin` | numeric(15,3) |  |  |
| `toleranceMax` | numeric(15,3) |  |  |
| `toleranceMin` | numeric(15,3) |  |  |
| `wrapper` | varchar(64) |  |  |

</details>

<details><summary><code><b>ProvisionMaterialAndWork</b></code> — Обеспечение материалом/работами <sub>(15 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `orderProductionStageId` | bigint | FK→[OrderProductionStage](#schedule-orderproductionstage) NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |
| `characteristicName` | varchar(100) |  |  |
| `characteristicUID` | varchar(36) |  |  |
| `dateShipment` | timestamptz |  |  |
| `nomenclatureName` | varchar(100) | NOT NULL |  |
| `nomenclatureUID` | varchar(36) | NOT NULL |  |
| `purposeUID` | varchar(36) |  |  |
| `quantity` | numeric(15,3) | NOT NULL |  |
| `storageName` | varchar(50) |  |  |
| `storageUID` | varchar(36) |  |  |

</details>

<details><summary><code><b>TypeWorkCenter</b></code> — Тип рабочего центра стадии <sub>(14 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `orderProductionStageId` | bigint | FK→[OrderProductionStage](#schedule-orderproductionstage) NOT NULL |  |
| `equipmentId` | varchar(64) |  |  |
| `workTime` | numeric(12,3) |  |  |
| `uomTimeId` | bigint |  |  |
| `isUse` | boolean |  |  |
| `variantInvoice` | varchar(256) |  |  |
| `loading` | numeric(12,3) |  |  |
| `workTimeStandart` | numeric(12,3) |  |  |
| `loadingStandart` | numeric(12,3) |  |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>WasteMaterial</b></code> — Отходной материал <sub>(12 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `orderProductionStageId` | bigint | FK→[OrderProductionStage](#schedule-orderproductionstage) NOT NULL |  |
| `nomenclatureUID` | varchar(36) | NOT NULL |  |
| `nomenclatureName` | varchar(100) | NOT NULL |  |
| `quantity` | numeric(15,3) | NOT NULL |  |
| `dateShipment` | timestamptz |  |  |
| `storageUID` | varchar(36) |  |  |
| `storageName` | varchar(50) |  |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

### Отгрузка

<details><summary><code><b>PackingList</b></code> — Упаковочный лист <sub>(28 атр., 6 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `docNum` | varchar(64) | NOT NULL | Номер документа |
| `documentDate` | timestamptz | NOT NULL |  |
| `status` | varchar(32) | NOT NULL | Статус |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |
| `amendmentDateTime` | timestamptz |  |  |
| `amendmentReason` | varchar(256) |  |  |
| `deletedCoilsList` | text |  |  |
| `note` | varchar(256) |  |  |
| `palletSupplierId` | bigint |  |  |
| `qualityCertificateId` | bigint |  |  |
| `rejectionReason` | varchar(256) |  |  |
| `shippingOrderId` | bigint | FK→[ShippingOrder](#schedule-shippingorder) NOT NULL |  |
| `shippingOrderPositionId` | bigint | FK→[ShippingOrderPosition](#schedule-shippingorderposition) NOT NULL |  |
| `statusChangeDate` | timestamptz | NOT NULL |  |
| `tnStorageId` | uuid |  |  |
| `ttnStorageId` | uuid |  |  |
| `plFileId` | uuid |  |  |
| `userFullName` | varchar(256) |  |  |
| `transportAssignmentPosId` | bigint | FK→[TransportAssignmentPos](#schedule-transportassignmentpos) NOT NULL |  |
| `confirmAdjustmentPackingListUserId` | uuid |  |  |
| `transportAssignmentId` | bigint | FK→[TransportAssignment](#schedule-transportassignment) NOT NULL |  |
| `firstNum` | varchar(64) | NOT NULL |  |
| `parentId` | bigint |  |  |
| `parentNum` | varchar(64) |  |  |

</details>

<details><summary><code><b>PackingListLineageBackfillReport</b></code> — Отчёт восстановления lineage у. листов <sub>(7 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `packingListId` | bigint | NOT NULL |  |
| `packingListNum` | varchar(64) |  |  |
| `transportAssignmentId` | bigint | NOT NULL |  |
| `transportAssignmentPosId` | bigint | NOT NULL |  |
| `reason` | text | NOT NULL |  |
| `createdAt` | timestamptz | NOT NULL | Создано |

</details>

<details><summary><code><b>PackingListPosition</b></code> — Позиция упаковочного листа <sub>(9 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `packingListId` | bigint | FK→[PackingList](#schedule-packinglist) NOT NULL |  |
| `materialId` | bigint | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |
| `coilStatus` | varchar(32) | NOT NULL |  |
| `grossWeight2` | numeric(15,3) |  |  |

</details>

<details><summary><code><b>PositionShiftShippingAssignment</b></code> — Позиция задания отгрузки в смену <sub>(16 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `idShiftShippingAssignment` | bigint | FK→[ShiftShippingAssignment](#schedule-shiftshippingassignment) NOT NULL |  |
| `thickness` | numeric(7,3) | NOT NULL | Толщина |
| `width` | numeric(12,3) | NOT NULL | Ширина |
| `steelMark` | varchar(32) | NOT NULL | Марка стали |
| `ntd` | varchar(128) | NOT NULL |  |
| `surface` | varchar(16) | NOT NULL |  |
| `edge` | varchar(32) | NOT NULL |  |
| `specificationNumber` | varchar(32) | NOT NULL |  |
| `specificationItemNumber` | text | NOT NULL |  |
| `orderNumber` | varchar(32) | NOT NULL | Номер заказа |
| `station` | varchar(32) | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>QualityCertificateStub</b></code> — Заглушка сертификата качества <sub>(7 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `status` | varchar(32) | NOT NULL | Статус |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |
| `number` | text |  |  |

</details>

<details><summary><code><b>SelectedRoll</b></code> — Отобранный рулон под отгрузку <sub>(11 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `materialId` | bigint | NOT NULL |  |
| `nomenclature` | uuid | NOT NULL | Номенклатура |
| `characteristics` | uuid | NOT NULL |  |
| `specPosNum` | text |  |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |
| `orderClientId` | bigint | FK→[CustomerOrder](#schedule-customerorder) NOT NULL |  |
| `transportAssignmentId` | bigint | FK→[TransportAssignment](#schedule-transportassignment) NOT NULL |  |

</details>

<details><summary><code><b>ShiftShipment</b></code> — Отгрузка смены <sub>(11 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `idPositionShiftShippingAssignment` | bigint | FK→[PositionShiftShippingAssignment](#schedule-positionshiftshippingassignment) NOT NULL |  |
| `shift` | integer | NOT NULL | Номер смены |
| `railRoadT` | numeric(12,3) |  |  |
| `railCars` | integer |  |  |
| `truckT` | numeric(12,3) |  |  |
| `truck` | integer |  |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>ShiftShippingAssignment</b></code> — Задание отгрузки в смену <sub>(10 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `fileShiftShippingAssignment` | varchar(256) | NOT NULL |  |
| `authorShiftShippingAssignment` | varchar(128) | NOT NULL |  |
| `statusShiftShippingAssignment` | varchar(32) | NOT NULL |  |
| `creationDate` | timestamptz | NOT NULL |  |
| `completionDate` | timestamptz | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>ShipmentQtyByDate</b></code> — Объём отгрузки по датам <sub>(9 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `idShippingItem` | bigint | FK→[ShippingItem](#schedule-shippingitem) NOT NULL |  |
| `shippingDate` | timestamptz |  |  |
| `quantityT` | numeric(7,2) |  |  |
| `vehicleQty` | integer | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>ShippingItem</b></code> — Позиция графика отгрузки <sub>(20 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `idShippingSchedule` | bigint | FK→[ShippingSchedule](#schedule-shippingschedule) NOT NULL |  |
| `rolledType` | varchar(16) | NOT NULL |  |
| `thickness` | numeric(5,3) | NOT NULL | Толщина |
| `width` | numeric(5,3) | NOT NULL | Ширина |
| `steelMark` | varchar(32) | NOT NULL | Марка стали |
| `ntd` | varchar(128) | NOT NULL |  |
| `surface` | varchar(16) | NOT NULL |  |
| `edge` | varchar(32) | NOT NULL |  |
| `specificationNumber` | varchar(32) | NOT NULL |  |
| `specificationItemNumber` | text | NOT NULL |  |
| `transportMode` | varchar(32) | NOT NULL |  |
| `capacity` | integer | NOT NULL |  |
| `customer` | varchar(128) | NOT NULL |  |
| `station` | varchar(32) |  |  |
| `notes` | varchar(256) |  |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>ShippingOrder</b></code> — Наряд на отгрузку <sub>(25 атр., 4 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `num` | varchar(64) | NOT NULL | Номер |
| `date` | timestamptz | NOT NULL |  |
| `customerOrderId` | uuid | NOT NULL |  |
| `deliveryTerms` | varchar(1000) |  |  |
| `consigneeId` | uuid |  |  |
| `customerId` | uuid |  |  |
| `truckMark` | varchar(256) |  |  |
| `deliveryAddress` | varchar(512) |  |  |
| `additionalSpecConditions` | text |  |  |
| `note` | text |  |  |
| `status` | varchar(32) |  | Статус |
| `powerOfAttorney` | varchar(256) |  |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |
| `driver` | varchar(64) |  |  |
| `employeeFullName` | varchar(64) |  |  |
| `orderClientNum` | varchar(256) |  |  |
| `plannedLoadingDate` | timestamptz |  |  |
| `statusLocalize` | varchar(512) | NOT NULL |  |
| `transportType` | varchar(256) | NOT NULL |  |
| `truckPlateNum` | varchar(15) | NOT NULL |  |
| `transportAssignmentId` | bigint | FK→[TransportAssignment](#schedule-transportassignment) NOT NULL |  |

</details>

<details><summary><code><b>ShippingOrderPosition</b></code> — Позиция наряда на отгрузку <sub>(13 атр., 3 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `shippingOrderId` | bigint | FK→[ShippingOrder](#schedule-shippingorder) NOT NULL |  |
| `specificationPositionNum` | text |  |  |
| `materialId` | uuid | NOT NULL |  |
| `characteristicId` | uuid | NOT NULL |  |
| `weight` | numeric(15,3) |  | Вес |
| `warehouseId` | uuid |  |  |
| `accountingWeight` | varchar(64) |  |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |
| `transportAssignmentId` | bigint | FK→[TransportAssignment](#schedule-transportassignment) NOT NULL |  |

</details>

<details><summary><code><b>ShippingSchedule</b></code> — График отгрузки <sub>(7 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `effectiveMonth` | timestamptz | NOT NULL |  |
| `planName` | varchar(256) | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>TransportAssignment</b></code> — Транспортная накладная (задание) <sub>(38 атр., 5 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `assignmentNum` | text | NOT NULL |  |
| `assignmentDate` | timestamptz | NOT NULL |  |
| `organizationId` | uuid | NOT NULL |  |
| `transportType` | varchar(256) | NOT NULL |  |
| `carrierId` | uuid | NOT NULL |  |
| `carrierAccountNum` | varchar(34) |  |  |
| `carrierBankName` | varchar(256) |  |  |
| `carrierCorrespondentAccount` | varchar(20) |  |  |
| `carrierBankBik` | varchar(9) |  |  |
| `truckMark` | varchar(256) |  |  |
| `truckType` | text |  |  |
| `truckPlateNum` | varchar(15) |  |  |
| `driverFullName` | varchar(64) |  |  |
| `employeeFullName` | varchar(64) |  |  |
| `plannedLoadingDate` | timestamptz |  |  |
| `arrivalDateTime` | timestamptz |  |  |
| `isCancel` | boolean |  |  |
| `departureDateTime` | timestamptz |  |  |
| `unconfirmedDepartureDateTime` | timestamptz |  |  |
| `loadingZoneCode` | varchar(64) |  |  |
| `sorterGlobalId` | uuid |  |  |
| `supervisorGlobalId` | uuid |  |  |
| `trailer` | varchar(64) |  |  |
| `trailerPlateNum` | varchar(12) |  |  |
| `capacity` | numeric(15,3) |  |  |
| `truckLoadCapacity` | numeric(15,3) |  |  |
| `additionalInfo` | text |  |  |
| `note` | text |  |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |
| `isArrived` | boolean |  |  |
| `shift` | varchar(64) |  | Номер смены |
| `externalId` | uuid |  |  |
| `oldId` | uuid |  |  |
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `consignorId` | uuid |  |  |

</details>

<details><summary><code><b>TransportAssignmentPos</b></code> — Позиция транспортной накладной <sub>(29 атр., 3 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `orderNum` | varchar(64) | NOT NULL | Номер заказа |
| `orderDate` | timestamptz | NOT NULL |  |
| `customerOrderId` | uuid | NOT NULL |  |
| `deliveryTerms` | varchar(1000) |  |  |
| `consigneeId` | uuid |  |  |
| `customerId` | uuid |  |  |
| `customerAccountNum` | varchar(34) |  |  |
| `customerBankName` | varchar(256) |  |  |
| `customerCorrespondentAccount` | varchar(20) |  |  |
| `customerBankBik` | varchar(9) |  |  |
| `deliveryAddress` | varchar(512) |  |  |
| `additionalSpecConditions` | text |  |  |
| `note` | text |  |  |
| `powerOfAttorney` | varchar(256) |  |  |
| `specPosNum` | text |  |  |
| `nomenclature` | uuid |  | Номенклатура |
| `characteristic` | uuid |  |  |
| `weight` | numeric(15,3) |  | Вес |
| `warehouse` | varchar(64) |  |  |
| `accountingWeight` | text |  |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |
| `shippingOrderId` | bigint | FK→[ShippingOrder](#schedule-shippingorder) |  |
| `transportAssignmentId` | bigint | FK→[TransportAssignment](#schedule-transportassignment) NOT NULL |  |
| `deliveryZone` | varchar(50) |  |  |
| `orderPosNum` | varchar(10) |  | Номер позиции заказа |

</details>

### Планирование производства

<details><summary><code><b>AggregateAssignment</b></code> — Назначение на агрегат (суточное) <sub>(18 атр., 3 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `dailyAggregatePlanId` | bigint | FK→[DailyAggregatePlan](#schedule-dailyaggregateplan) NOT NULL |  |
| `orderNum` | varchar(32) |  | Номер заказа |
| `orderPosNum` | varchar(64) |  | Номер позиции заказа |
| `productionStageNum` | varchar(64) |  |  |
| `originalNomenclature` | varchar(128) | NOT NULL |  |
| `targetNomenclature` | varchar(128) | NOT NULL |  |
| `shift` | integer | NOT NULL | Номер смены |
| `totalWeight` | numeric(7,2) | NOT NULL |  |
| `plannedWeight` | numeric(7,2) |  |  |
| `purpose` | varchar(150) |  |  |
| `customer` | varchar(128) |  |  |
| `specNo` | varchar(16) |  |  |
| `itemNo` | varchar(4) |  |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>AggregationMount</b></code> — Агрегатная привязка (накопитель) <sub>(12 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `documentAggregationId` | bigint | FK→[DocumentAggregation](#schedule-documentaggregation) NOT NULL |  |
| `mountNum` | bigint | NOT NULL |  |
| `mountNorm` | numeric(15,3) | NOT NULL |  |
| `mountStatus` | varchar(32) | NOT NULL |  |
| `plannedFeedTime` | timestamptz | NOT NULL |  |
| `aggregate` | varchar(64) | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |
| `inheritedRemainderToNorm` | numeric(15,3) |  |  |

</details>

<details><summary><code><b>ChangeLog</b></code> — Журнал изменений плана <sub>(9 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `actionDate` | timestamptz | NOT NULL |  |
| `elementId` | bigint | FK→[ChangeLogElement](#schedule-changelogelement) NOT NULL |  |
| `action` | varchar(128) | NOT NULL |  |
| `actionUser` | varchar(128) | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>ChangeLogElement</b></code> — Элемент журнала изменений <sub>(7 атр., 2 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `section` | varchar(32) | NOT NULL |  |
| `entityName` | varchar(64) | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>ChangeLogElementAction</b></code> — Действие над элементом изменений <sub>(7 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `elementId` | bigint | FK→[ChangeLogElement](#schedule-changelogelement) NOT NULL |  |
| `action` | varchar(128) | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>ChangeLogParam</b></code> — Параметр журнала изменений <sub>(9 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `changeLogId` | bigint | FK→[ChangeLog](#schedule-changelog) NOT NULL |  |
| `param` | varchar(128) | NOT NULL |  |
| `oldValue` | text |  |  |
| `newValue` | text |  |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>DailyAggregatePlan</b></code> — Суточный план по агрегату <sub>(8 атр., 4 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `dailyOrderVolumePlanId` | bigint | FK→[DailyOrderVolumePlan](#schedule-dailyordervolumeplan) NOT NULL |  |
| `processingAreaId` | bigint | NOT NULL |  |
| `equipmentCode` | varchar(64) | NOT NULL | Код оборудования/агрегата |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>DailyOrderVolumePlan</b></code> — Суточный план объёма заказов <sub>(11 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `num` | varchar(64) | NOT NULL | Номер |
| `fileName` | varchar(255) | NOT NULL |  |
| `author` | varchar(128) | NOT NULL |  |
| `status` | varchar(32) | NOT NULL | Статус |
| `creationDate` | timestamptz | NOT NULL |  |
| `completionDate` | timestamptz | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>DocumentAggregation</b></code> — Документ агрегирования <sub>(13 атр., 3 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `aggregationPlanId` | bigint | FK→[DailyAggregatePlan](#schedule-dailyaggregateplan) NOT NULL |  |
| `docNum` | varchar(100) | NOT NULL | Номер документа |
| `author` | varchar(256) | NOT NULL |  |
| `docStatus` | varchar(32) | NOT NULL |  |
| `createdDocAt` | timestamptz | NOT NULL |  |
| `planDay` | timestamptz | NOT NULL |  |
| `shift` | varchar(10) | NOT NULL | Номер смены |
| `brigade` | varchar(10) | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>MonthlyProductionSchedule</b></code> — Месячный план производства <sub>(10 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `planName` | varchar(256) | NOT NULL |  |
| `effectiveMonth` | varchar(16) | NOT NULL |  |
| `fileName` | varchar(255) | NOT NULL |  |
| `author` | varchar(128) | NOT NULL |  |
| `uploadDateTime` | timestamptz | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>MonthlyProductionScheduleItem</b></code> — Позиция месячного плана <sub>(11 атр., 3 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `monthlyProductionScheduleId` | bigint | FK→[MonthlyProductionSchedule](#schedule-monthlyproductionschedule) NOT NULL |  |
| `equipmentCode` | varchar(64) | NOT NULL | Код оборудования/агрегата |
| `inputNomenclature` | varchar(128) | NOT NULL |  |
| `outputNomenclature` | varchar(128) | NOT NULL |  |
| `productionStageOrderNumber` | varchar(256) |  |  |
| `specificationPositionCustomer` | varchar(256) |  |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>MountPosition</b></code> — Позиция агрегатной привязки <sub>(17 атр., 5 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `mountId` | bigint | FK→[AggregationMount](#schedule-aggregationmount) NOT NULL |  |
| `documentId` | bigint | FK→[DocumentAggregation](#schedule-documentaggregation) NOT NULL |  |
| `materialId` | bigint |  |  |
| `planTaskId` | bigint | FK→[AggregateAssignment](#schedule-aggregateassignment) NOT NULL |  |
| `queueNum` | bigint | NOT NULL |  |
| `sampleTake` | boolean | NOT NULL |  |
| `positionStatus` | varchar(32) | NOT NULL |  |
| `cutMultiplicity` | numeric(15,3) |  |  |
| `unitType` | varchar(32) | NOT NULL |  |
| `formingAt` | timestamptz | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |
| `errorMessage` | varchar(1024) |  |  |
| `isMaterialBlock` | boolean | NOT NULL |  |

</details>

<details><summary><code><b>MountTransfer</b></code> — Передача агрегатной привязки <sub>(7 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `mountPositionId` | bigint | FK→[MountPosition](#schedule-mountposition) |  |
| `equipmentTransferId` | bigint | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>PTCParameter</b></code> — Параметр ПТС <sub>(13 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `mountPositionId` | bigint | FK→[MountPosition](#schedule-mountposition) NOT NULL |  |
| `paramCode` | varchar(256) | NOT NULL |  |
| `paramName` | varchar(256) |  |  |
| `targetInputValue` | varchar(256) |  |  |
| `minPtcValue` | varchar(256) |  |  |
| `targetPtcValue` | varchar(256) |  |  |
| `maxPtcValue` | varchar(256) |  |  |
| `ptcSection` | varchar(128) |  |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

<details><summary><code><b>ProductionQuantityByDate</b></code> — Выпуск по датам (план/факт) <sub>(8 атр., 1 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | bigint | **PK** NOT NULL | Идентификатор |
| `monthlyProductionScheduleItemId` | bigint | FK→[MonthlyProductionScheduleItem](#schedule-monthlyproductionscheduleitem) NOT NULL |  |
| `productionDay` | bigint | NOT NULL |  |
| `plannedQuantity` | numeric(15,3) | NOT NULL |  |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

### Служебное

<details><summary><code><b>FileInfo</b></code> — Файл (вложение) <sub>(15 атр., 0 связей)</sub></summary>

| Атрибут | Тип | Ключ | Описание |
|---|---|---|---|
| `id` | uuid | **PK** NOT NULL | Идентификатор записи |
| `fileName` | text | NOT NULL | Имя файла |
| `size` | bigint | NOT NULL | Размер файла |
| `mimeType` | text | NOT NULL | MIME-тип |
| `bucketName` | text | NOT NULL | Имя корзины |
| `tag` | text | NOT NULL | Тэг |
| `objectName` | text | NOT NULL | Имя объекта в корзине |
| `exId` | text |  | Идентификатор записи из внешней системы |
| `isDeleted` | boolean | NOT NULL | Признак удаления файла |
| `exDocId` | text |  | Внешний идентификатор документа. Заполняется для интеграционного потока ТСД на ТМЦ |
| `docId` | bigint |  | Идентификатор внутреннего документа в СУПП |
| `createdBy` | uuid | NOT NULL | Кто создал |
| `createdAt` | timestamptz | NOT NULL | Создано |
| `updatedBy` | uuid | NOT NULL | Кто изменил |
| `updatedAt` | timestamptz | NOT NULL | Изменено |

</details>

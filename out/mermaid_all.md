# Mermaid: карта связей сущностей (Entity Map)

> Генерируется скриптом `entity-map/build_map.py`. Не редактировать вручную.

## 0. Обзор: подсистемы и кросс-системные связи

```mermaid
flowchart LR
    crs["ЦХП (crs)<br/>(crs)"]:::sys_crs
    demo["demo<br/>(demo)"]:::sys_demo
    pulse["Мониторинг (pulse)<br/>(pulse)"]:::sys_pulse
    qual["Качество (qual)<br/>(qual)"]:::sys_qual
    schedule["Графикование (schedule)<br/>(schedule)"]:::sys_schedule

    qual -.->|QualUnit.unitId| crs
    pulse -.->|PerformanceOperSeqMaterial.pmdlMaterialCode| crs
    qual -.->|TechnologicalProtocol.coilId| pulse
    schedule -.->|DailyAggregatePlan.equipmentCode| crs
    schedule -.->|PackingList.qualityCertificateId| qual
    pulse -.->|PerformanceOperSeqMaterial.orderNumber| schedule
    classDef sys_crs fill:#2980b922,stroke:#2980b9,stroke-width:2px;
    classDef sys_demo fill:#c0392b22,stroke:#c0392b,stroke-width:2px;
    classDef sys_pulse fill:#e67e2222,stroke:#e67e22,stroke-width:2px;
    classDef sys_qual fill:#8e44ad22,stroke:#8e44ad,stroke-width:2px;
    classDef sys_schedule fill:#27ae6022,stroke:#27ae60,stroke-width:2px;
    linkStyle default stroke:#556,stroke-width:1.2px;
```

## 1. Детальные ER-диаграммы по кластерам

### 1.1 ЦХП (crs) — Документы (13 сущ.)

```mermaid
erDiagram
    %% AccompanyingDocument — Сопроводительный документ [8 атр.]
    crs_AccompanyingDocument {
        bigint id PK "Идентификатор"
        bigint receiptDocId FK
    }
    %% Doc — Документ СУПП (заказ/требование/отгрузка) [149 атр.]
    crs_Doc {
        bigint id PK "Идентификатор"
        bigint shipId FK
    }
    %% DocAttr — Атрибут документа [15 атр.]
    crs_DocAttr {
        bigint id PK "Идентификатор"
        bigint docId FK "Идентификатор документа"
    }
    %% DocPos — Позиция документа [158 атр.]
    crs_DocPos {
        bigint id PK "Идентификатор"
        bigint docId FK "Идентификатор документа"
        bigint parentId FK
        bigint lastStatusId FK
        bigint reqPosId FK
        bigint shipPosId FK
        bigint deputyPosId FK
    }
    %% DocPosAttr — Атрибут позиции документа [15 атр.]
    crs_DocPosAttr {
        bigint id PK "Идентификатор"
        bigint docPosId FK
    }
    %% DocPosLimitUnit — Лимит позиции по ЕДИ [13 атр.]
    crs_DocPosLimitUnit {
        bigint id PK "Идентификатор"
        bigint docPosId FK
    }
    %% DocPosStatus — Статус позиции документа [144 атр.]
    crs_DocPosStatus {
        bigint id PK "Идентификатор"
        bigint docPosStatusIdPrev FK
        bigint docId FK "Идентификатор документа"
        bigint docPosId FK
        bigint operId FK
    }
    %% DocPosStatusAttr — Атрибут статуса позиции [16 атр.]
    crs_DocPosStatusAttr {
        bigint id PK "Идентификатор"
        bigint docPosStatusId FK
        bigint prevStatusAttrId FK
    }
    %% DocPosUnit — ЕДИ в позиции документа [144 атр.]
    crs_DocPosUnit {
        bigint id PK "Идентификатор"
        bigint docId FK "Идентификатор документа"
        bigint docPosStatusId FK
        bigint privateChemId FK
        bigint unitId FK
    }
    %% DocPosUnitAttr — Атрибут ЕДИ позиции [16 атр.]
    crs_DocPosUnitAttr {
        bigint id PK "Идентификатор"
        bigint docPosUnitId FK
    }
    %% DocPosWork — Работы по позиции документа [18 атр.]
    crs_DocPosWork {
        bigint id PK "Идентификатор"
        bigint docPosId FK
    }
    %% LogExchangeMtsd — Журнал обмена с МТСД (весы) [10 атр.]
    crs_LogExchangeMtsd {
        bigint id PK "Идентификатор"
        bigint docId FK "Идентификатор документа"
    }
    %% PendingAssignmentRegistry — Реестр отложенных назначений [11 атр.]
    crs_PendingAssignmentRegistry {
        bigint id PK "Идентификатор"
    }
    crs_Doc ||--|{ crs_AccompanyingDocument : "FK receiptDocId (RESTRICT)"
    crs_Doc ||--|{ crs_Doc : "FK shipId (RESTRICT)"
    crs_Doc ||--|{ crs_DocAttr : "FK docId (CASCADE)"
    crs_DocPosStatus ||--|{ crs_DocPos : "FK lastStatusId"
    crs_DocPos ||--|{ crs_DocPos : "FK deputyPosId"
    crs_DocPos ||--|{ crs_DocPos : "FK parentId"
    crs_DocPos ||--|{ crs_DocPos : "FK reqPosId"
    crs_DocPos ||--|{ crs_DocPos : "FK shipPosId"
    crs_Doc ||--|{ crs_DocPos : "FK docId (CASCADE)"
    crs_DocPos ||--|{ crs_DocPosAttr : "FK docPosId (CASCADE)"
    crs_DocPos ||--|{ crs_DocPosLimitUnit : "FK docPosId (CASCADE)"
    crs_DocPosStatus ||--|{ crs_DocPosStatus : "FK docPosStatusIdPrev"
    crs_DocPos ||--|{ crs_DocPosStatus : "FK docPosId (CASCADE)"
    crs_Doc ||--|{ crs_DocPosStatus : "FK docId (CASCADE)"
    crs_DocPosStatusAttr ||--|{ crs_DocPosStatusAttr : "FK prevStatusAttrId"
    crs_DocPosStatus ||--|{ crs_DocPosStatusAttr : "FK docPosStatusId (CASCADE)"
    crs_DocPosStatus ||--|{ crs_DocPosUnit : "FK docPosStatusId (CASCADE)"
    crs_Doc ||--|{ crs_DocPosUnit : "FK docId (CASCADE)"
    crs_DocPosUnit ||--|{ crs_DocPosUnitAttr : "FK docPosUnitId (CASCADE)"
    crs_DocPos ||--|{ crs_DocPosWork : "FK docPosId (CASCADE)"
    crs_Doc ||--|{ crs_LogExchangeMtsd : "FK docId (CASCADE)"
```

### 1.2 ЦХП (crs) — Единицы хранения (ЕДИ) и материалы (24 сущ.)

```mermaid
erDiagram
    %% Chem — Химия (марка сплава) [249 атр.]
    crs_Chem {
        bigint id PK "Идентификатор"
    }
    %% ChemAttr — Атрибут химии [16 атр.]
    crs_ChemAttr {
        bigint id PK "Идентификатор"
        bigint chemId FK
    }
    %% ChemToUnit — Привязка химии к ЕДИ [9 атр.]
    crs_ChemToUnit {
        bigint id PK "Идентификатор"
        bigint storeId FK
        bigint chemId FK
        bigint unitId FK
    }
    %% ChemVal — Значение элемента химии [15 атр.]
    crs_ChemVal {
        bigint id PK "Идентификатор"
        bigint chemId FK
    }
    %% Dop — Доп (дополнительный признак ТМЦ) [248 атр.]
    crs_Dop {
        bigint id PK "Идентификатор"
    }
    %% DopAttr — Атрибут допа [16 атр.]
    crs_DopAttr {
        bigint id PK "Идентификатор"
        bigint dopId FK
    }
    %% DopToUnit — Привязка допа к ЕДИ [9 атр.]
    crs_DopToUnit {
        bigint id PK "Идентификатор"
        bigint storeId FK
        bigint dopId FK
        bigint unitId FK
    }
    %% DopVal — Значение допа [15 атр.]
    crs_DopVal {
        bigint id PK "Идентификатор"
        bigint dopId FK
    }
    %% Energy — Потребление энергии [7 атр.]
    crs_Energy {
        bigint id PK "Идентификатор"
        bigint operId FK
    }
    %% EnergyPosition — Позиция потребления энергии [10 атр.]
    crs_EnergyPosition {
        bigint id PK "Идентификатор"
        bigint energyId FK
    }
    %% HistoryWeighting — История взвешиваний ЕДИ [10 атр.]
    crs_HistoryWeighting {
        bigint id PK "Идентификатор"
        bigint unitId FK
    }
    %% Material — Материал / номенклатура (справ.) [31 атр.]
    crs_Material {
        varchar code PK
    }
    %% PtcProduction — Данные ПТС производства [11 атр.]
    crs_PtcProduction {
        bigint id PK "Идентификатор"
        bigint pdiId FK
    }
    %% Quantity — Количество ЕДИ (движение) [23 атр.]
    crs_Quantity {
        bigint id PK "Идентификатор"
        bigint unitId FK
        bigint operUnitId FK
        bigint operSeqId FK
        bigint operId FK
        bigint privateChemId FK
    }
    %% ReturnedWaste — Возвратные отходы [11 атр.]
    crs_ReturnedWaste {
        bigint id PK "Идентификатор"
        bigint unitId FK
    }
    %% ScaleResult — Результат весовой (весы/рулон) [10 атр.]
    crs_ScaleResult {
        bigint id PK "Идентификатор"
    }
    %% Store — Ячейка хранения ЕДИ (склад) [151 атр.]
    crs_Store {
        bigint id PK "Идентификатор"
        bigint unitId FK
        bigint operUnitId FK
        bigint operSeqId FK
        bigint operId FK
        bigint docPosStatusId FK
        bigint inheritZoneId FK
        bigint inheritStandId FK
        bigint inheritTaraId FK
        bigint inheritQualId FK
        bigint mainChemId FK
        bigint mainDopId FK
        bigint preQualId FK
        bigint preStandId FK
    }
    %% StoreAttr — Атрибут хранения [17 атр.]
    crs_StoreAttr {
        bigint id PK "Идентификатор"
        bigint storeId FK
        bigint inheritId FK
        bigint preValId FK
    }
    %% TareStory — Тара: история состояний [14 атр.]
    crs_TareStory {
        bigint id PK "Идентификатор"
        bigint unitId FK
        bigint tareStatusId FK
    }
    %% Unit — Единица хранения (ЕДИ) — рулон/пачка/лист [138 атр.]
    crs_Unit {
        bigint id PK "Идентификатор"
        bigint firstStoreId FK
        bigint lastStoreId FK
        bigint lastQuantityId FK
        bigint operTechId FK
        bigint operPackId FK
        bigint inheritMaterialCode FK
        bigint preMaterialCode FK
    }
    %% UnitAttr — Атрибут ЕДИ [17 атр.]
    crs_UnitAttr {
        bigint id PK "Идентификатор"
        bigint unitId FK
        bigint inheritId FK
        bigint preValId FK
    }
    %% UnitBlock — Блокировка ЕДИ [16 атр.]
    crs_UnitBlock {
        bigint id PK "Идентификатор"
        bigint unitId FK
        bigint operUnitId FK
        bigint docPosStatusId FK
    }
    %% UnitGenealogy — Генеалогия ЕДИ (переделы) [11 атр.]
    crs_UnitGenealogy {
        bigint id PK "Идентификатор"
        bigint unitId FK
        bigint operId FK
        bigint operGroupUnitId FK
    }
    %% UnitQS — Маршрут ЕДИ по ячейкам [22 атр.]
    crs_UnitQS {
        bigint id PK "Идентификатор"
        bigint unitId FK
        bigint storeId FK
        bigint quantityId FK
        bigint operId FK
        bigint operSeqId FK
        bigint operUnitId FK
        bigint nextQSId FK
        bigint nextQuantityQSId FK
        bigint nextStoreQSId FK
        bigint prevQSId FK
        bigint prevQuantityQSId FK
        bigint prevStoreQSId FK
    }
    crs_Chem ||--|{ crs_ChemAttr : "FK chemId (CASCADE)"
    crs_Chem ||--|{ crs_ChemToUnit : "FK chemId (CASCADE)"
    crs_Store ||--|{ crs_ChemToUnit : "FK storeId (CASCADE)"
    crs_Unit ||--|{ crs_ChemToUnit : "FK unitId (CASCADE)"
    crs_Chem ||--|{ crs_ChemVal : "FK chemId (CASCADE)"
    crs_Dop ||--|{ crs_DopAttr : "FK dopId (CASCADE)"
    crs_Dop ||--|{ crs_DopToUnit : "FK dopId (CASCADE)"
    crs_Store ||--|{ crs_DopToUnit : "FK storeId (CASCADE)"
    crs_Unit ||--|{ crs_DopToUnit : "FK unitId (CASCADE)"
    crs_Dop ||--|{ crs_DopVal : "FK dopId (CASCADE)"
    crs_Energy ||--|{ crs_EnergyPosition : "FK energyId (CASCADE)"
    crs_Unit ||--|{ crs_HistoryWeighting : "FK unitId (RESTRICT)"
    crs_Chem ||--|{ crs_Quantity : "FK privateChemId"
    crs_Unit ||--|{ crs_Quantity : "FK unitId (CASCADE)"
    crs_Unit ||--|{ crs_ReturnedWaste : "FK unitId (RESTRICT)"
    crs_Chem ||--|{ crs_Store : "FK mainChemId"
    crs_Dop ||--|{ crs_Store : "FK mainDopId"
    crs_Store ||--|{ crs_Store : "FK inheritQualId"
    crs_Store ||--|{ crs_Store : "FK inheritStandId"
    crs_Store ||--|{ crs_Store : "FK inheritTaraId"
    crs_Store ||--|{ crs_Store : "FK inheritZoneId"
    crs_Store ||--|{ crs_Store : "FK preQualId"
    crs_Store ||--|{ crs_Store : "FK preStandId"
    crs_Store ||--|{ crs_Store : "FK preTaraId"
    crs_Store ||--|{ crs_Store : "FK preZoneId"
    crs_Unit ||--|{ crs_Store : "FK unitId (CASCADE)"
    crs_StoreAttr ||--|{ crs_StoreAttr : "FK inheritId (RESTRICT)"
    crs_StoreAttr ||--|{ crs_StoreAttr : "FK preValId (RESTRICT)"
    crs_Store ||--|{ crs_StoreAttr : "FK storeId (CASCADE)"
    crs_TareStory ||--|{ crs_TareStory : "FK tareStatusId (RESTRICT)"
    crs_Unit ||--|{ crs_TareStory : "FK unitId (RESTRICT)"
    crs_Quantity ||--|{ crs_Unit : "FK lastQuantityId (RESTRICT)"
    crs_Store ||--|{ crs_Unit : "FK firstStoreId (RESTRICT)"
    crs_Store ||--|{ crs_Unit : "FK lastStoreId (RESTRICT)"
    crs_Unit ||--|{ crs_Unit : "FK inheritMaterialCode (RESTRICT)"
    crs_Unit ||--|{ crs_Unit : "FK preMaterialCode (RESTRICT)"
    crs_UnitAttr ||--|{ crs_UnitAttr : "FK inheritId (RESTRICT)"
    crs_UnitAttr ||--|{ crs_UnitAttr : "FK preValId (RESTRICT)"
    crs_Unit ||--|{ crs_UnitAttr : "FK unitId (CASCADE)"
    crs_Unit ||--|{ crs_UnitBlock : "FK unitId"
    crs_Unit ||--|{ crs_UnitGenealogy : "FK unitId (CASCADE)"
    crs_Quantity ||--|{ crs_UnitQS : "FK quantityId (CASCADE)"
    crs_Store ||--|{ crs_UnitQS : "FK storeId (CASCADE)"
    crs_UnitQS ||--|{ crs_UnitQS : "FK nextQSId"
    crs_UnitQS ||--|{ crs_UnitQS : "FK nextQuantityQSId"
    crs_UnitQS ||--|{ crs_UnitQS : "FK nextStoreQSId"
    crs_UnitQS ||--|{ crs_UnitQS : "FK prevQSId"
    crs_UnitQS ||--|{ crs_UnitQS : "FK prevQuantityQSId"
    crs_UnitQS ||--|{ crs_UnitQS : "FK prevStoreQSId"
    crs_Unit ||--|{ crs_UnitQS : "FK unitId (CASCADE)"
    %% внешняя: qual.QualUnit.unitId -> qual.QualUnit (qual хранит id единицы хранения (ЕДИ) из ЦХП)
    %% внешняя: qual.QualUnit.pmdlMaterialCode -> qual.QualUnit (код материала из общего справочника ЕДИС/PMDL)
    %% внешняя: qual.QualUnitBatch.pmdlMaterialCode -> qual.QualUnitBatch (код материала партии из ЕДИС/PMDL)
    %% внешняя: pulse.PerformanceOperSeqMaterial.pmdlMaterialCode -> pulse.PerformanceOperSeqMaterial (код материала операции из справочника ЕДИС/PMDL)
    %% внешняя: pulse.WorkOperation.coilId -> pulse.WorkOperation (рулон: coilId мониторинга ~ unitKey ЕДИ ЦХП)
    %% внешняя: pulse.TechnicalMetricRecord.coilId -> pulse.TechnicalMetricRecord (рулон: coilId ~ unitKey ЕДИ)
    %% внешняя: crs.ReturnedWaste.productionStageNum -> schedule.AggregateAssignment (стадия производства возвратных отходов ↔ назначение на агрегат)
```

### 1.3 ЦХП (crs) — Интеграция и служебное (7 сущ.)

```mermaid
erDiagram
    %% Counter — Счётчик (нумератор) [8 атр.]
    crs_Counter {
        bigint id PK "Идентификатор"
    }
    %% CounterNum — Текущий номер счётчика [13 атр.]
    crs_CounterNum {
        bigint id PK "Идентификатор"
        bigint counterId FK
    }
    %% FileInfo — Файл (вложение) [15 атр.]
    crs_FileInfo {
        uuid id PK "Идентификатор"
    }
    %% SettingsExtraInfo — Настройки (доп. информация) [8 атр.]
    crs_SettingsExtraInfo {
        bigint id PK "Идентификатор"
        bigint pdiId FK
    }
    %% SystemGenEvent — Системное событие [9 атр.]
    crs_SystemGenEvent {
        bigint id PK "Идентификатор"
    }
    %% SystemHistory — История системы [11 атр.]
    crs_SystemHistory {
        bigint id PK "Идентификатор"
    }
    %% XTranLog — Журнал распределённых транзакций [6 атр.]
    crs_XTranLog {
        bigint id PK "Идентификатор"
    }
    crs_Counter ||--|{ crs_CounterNum : "FK counterId (CASCADE)"
```

### 1.4 ЦХП (crs) — Операции производства (18 сущ.)

```mermaid
erDiagram
    %% Oper — Производственная операция (ЦХП) [32 атр.]
    crs_Oper {
        bigint id PK "Идентификатор"
        bigint docId FK "Идентификатор документа"
        bigint docPosStatusId FK
        bigint autoChangeDocPosId FK
    }
    %% OperEng — Оборудование в операции [9 атр.]
    crs_OperEng {
        bigint id PK "Идентификатор"
        bigint operSeqId FK
        bigint operId FK
    }
    %% OperEquipmentAccessory — Оснастка оборудования операции [9 атр.]
    crs_OperEquipmentAccessory {
        bigint id PK "Идентификатор"
        bigint operSeqId FK
        bigint operId FK
    }
    %% OperGroupUnit — Группа ЕДИ операции [8 атр.]
    crs_OperGroupUnit {
        bigint id PK "Идентификатор"
        bigint operId FK
    }
    %% OperMaterial — Материал операции [14 атр.]
    crs_OperMaterial {
        varchar code PK
        varchar materialCode FK
    }
    %% OperRule — Правило операции [8 атр.]
    crs_OperRule {
        varchar code PK
    }
    %% OperRuleMaterial — Материал по правилу операции [12 атр.]
    crs_OperRuleMaterial {
        bigint id PK "Идентификатор"
        varchar ruleCode FK
        varchar opMaterialCode FK
        varchar materialCode FK
    }
    %% OperSeq — Серия операции (рапорт) [140 атр.]
    crs_OperSeq {
        bigint id PK "Идентификатор"
        bigint operId FK
    }
    %% OperSeqAttr — Атрибут серии операции [17 атр.]
    crs_OperSeqAttr {
        bigint id PK "Идентификатор"
        bigint operSeqId FK
    }
    %% OperStaff — Персонал серии операции [9 атр.]
    crs_OperStaff {
        bigint id PK "Идентификатор"
        bigint operSeqId FK
        bigint operId FK
    }
    %% OperTool — Инструмент серии операции [11 атр.]
    crs_OperTool {
        bigint id PK "Идентификатор"
        bigint operSeqId FK
        bigint operId FK
    }
    %% OperUnit — Единица хранения (ЕДИ) в операции [166 атр.]
    crs_OperUnit {
        bigint id PK "Идентификатор"
        bigint operGroupUnitId FK
        bigint operSeqId FK
        bigint operId FK
        bigint unitId FK
        bigint privateChemId FK
    }
    %% OperUnitAttr — Атрибут ЕДИ операции [20 атр.]
    crs_OperUnitAttr {
        bigint id PK "Идентификатор"
        bigint operUnitId FK
    }
    %% OperationEmployee — Сотрудник на операции [16 атр.]
    crs_OperationEmployee {
        bigint id PK "Идентификатор"
        bigint operSeqId FK
    }
    %% OperationShift — Смена операции [9 атр.]
    crs_OperationShift {
        bigint id PK "Идентификатор"
        bigint shiftSheduleId FK
        bigint operSeqId FK
    }
    %% PDO — ПДО (план/факт по операциям) [8 атр.]
    crs_PDO {
        uuid id PK "Идентификатор"
        bigint operSeqId FK
    }
    %% PDOPosition — Позиция ПДО [9 атр.]
    crs_PDOPosition {
        bigint id PK "Идентификатор"
        uuid pDOId FK
    }
    %% Pdi — ПДИ (партия/идентификатор) [12 атр.]
    crs_Pdi {
        bigint id PK "Идентификатор"
        bigint docPosId FK
        bigint docPosUnitId FK
    }
    crs_OperSeq ||--|{ crs_OperEng : "FK operSeqId (CASCADE)"
    crs_Oper ||--|{ crs_OperEng : "FK operId (CASCADE)"
    crs_OperSeq ||--|{ crs_OperEquipmentAccessory : "FK operSeqId (CASCADE)"
    crs_Oper ||--|{ crs_OperEquipmentAccessory : "FK operId (CASCADE)"
    crs_Oper ||--|{ crs_OperGroupUnit : "FK operId (CASCADE)"
    crs_OperMaterial ||--|{ crs_OperRuleMaterial : "FK opMaterialCode (CASCADE)"
    crs_OperRule ||--|{ crs_OperRuleMaterial : "FK ruleCode (CASCADE)"
    crs_Oper ||--|{ crs_OperSeq : "FK operId (CASCADE)"
    crs_OperSeq ||--|{ crs_OperSeqAttr : "FK operSeqId (CASCADE)"
    crs_OperSeq ||--|{ crs_OperStaff : "FK operSeqId (CASCADE)"
    crs_Oper ||--|{ crs_OperStaff : "FK operId (CASCADE)"
    crs_OperSeq ||--|{ crs_OperTool : "FK operSeqId (CASCADE)"
    crs_Oper ||--|{ crs_OperTool : "FK operId (CASCADE)"
    crs_OperGroupUnit ||--|{ crs_OperUnit : "FK operGroupUnitId (CASCADE)"
    crs_OperSeq ||--|{ crs_OperUnit : "FK operSeqId (CASCADE)"
    crs_Oper ||--|{ crs_OperUnit : "FK operId (CASCADE)"
    crs_OperUnit ||--|{ crs_OperUnitAttr : "FK operUnitId (CASCADE)"
    crs_OperSeq ||--|{ crs_OperationEmployee : "FK operSeqId (RESTRICT)"
    crs_OperSeq ||--|{ crs_OperationShift : "FK operSeqId (RESTRICT)"
    crs_OperSeq ||--|{ crs_PDO : "FK operSeqId"
    crs_PDO ||--|{ crs_PDOPosition : "FK pDOId (CASCADE)"
    %% внешняя: qual.QualOper.pmdlOperCode -> qual.QualOper (код производственной операции из ЦХП)
```

### 1.5 ЦХП (crs) — Персонал и смены (3 сущ.)

```mermaid
erDiagram
    %% Personal — Персонал (сотрудник) [8 атр.]
    crs_Personal {
        bigint id PK "Идентификатор"
        bigint shiftSheduleId FK
    }
    %% ShiftShedule — График сменности [10 атр.]
    crs_ShiftShedule {
        bigint id PK "Идентификатор"
    }
    %% Substitution — Замещение (персонал) [11 атр.]
    crs_Substitution {
        bigint id PK "Идентификатор"
    }
    crs_ShiftShedule ||--|{ crs_Personal : "FK shiftSheduleId (RESTRICT)"
```

### 1.6 ЦХП (crs) — Прочее (1 сущ.)

```mermaid
erDiagram
    %% CorrectDoc [7 атр.]
    crs_CorrectDoc {
        bigint id PK "Идентификатор"
    }
```

### 1.7 ЦХП (crs) — Справочники (1 сущ.)

```mermaid
erDiagram
    %% RefAggregate — Справочник агрегатов/оборудования [7 атр.]
    crs_RefAggregate {
        bigint id PK "Идентификатор"
        bigint personalId FK
    }
    %% внешняя: pulse.WorkOperation.equipmentCode -> pulse.WorkOperation (агрегат: единый код оборудования)
    %% внешняя: pulse.Downtime.equipmentCode -> pulse.Downtime (агрегат: единый код оборудования)
    %% внешняя: schedule.DailyAggregatePlan.equipmentCode -> schedule.DailyAggregatePlan (агрегат суточного плана — из справочника оборудования)
    %% внешняя: schedule.MonthlyProductionScheduleItem.equipmentCode -> schedule.MonthlyProductionScheduleItem (агрегат позиции месячного плана)
```

### 1.8 ЦХП (crs) — Статистика (7 сущ.)

```mermaid
erDiagram
    %% DailyStat — Дневная статистика (заголовок) [9 атр.]
    crs_DailyStat {
        bigint id PK "Идентификатор"
    }
    %% DailyStatDocSummary — Дневная сводка по документам [12 атр.]
    crs_DailyStatDocSummary {
        bigint id PK "Идентификатор"
        bigint dailyStatId FK
    }
    %% DailyStatEquipmentSummary — Дневная сводка по оборудованию [11 атр.]
    crs_DailyStatEquipmentSummary {
        bigint id PK "Идентификатор"
        bigint dailyStatId FK
    }
    %% DailyStatMaterialAvailability — Наличие материалов по видам [12 атр.]
    crs_DailyStatMaterialAvailability {
        bigint id PK "Идентификатор"
        bigint dailyStatId FK
    }
    %% DailyStatMaterialSummary — Дневная сводка по материалам [10 атр.]
    crs_DailyStatMaterialSummary {
        bigint id PK "Идентификатор"
        bigint dailyStatId FK
    }
    %% DailyStatOperSummary — Дневная сводка по операциям [10 атр.]
    crs_DailyStatOperSummary {
        bigint id PK "Идентификатор"
        bigint dailyStatId FK
    }
    %% PlannedIndicator — Плановый показатель [8 атр.]
    crs_PlannedIndicator {
        bigint id PK "Идентификатор"
    }
    crs_DailyStat ||--|{ crs_DailyStatDocSummary : "FK dailyStatId (CASCADE)"
    crs_DailyStat ||--|{ crs_DailyStatEquipmentSummary : "FK dailyStatId (CASCADE)"
    crs_DailyStat ||--|{ crs_DailyStatMaterialAvailability : "FK dailyStatId (CASCADE)"
    crs_DailyStat ||--|{ crs_DailyStatMaterialSummary : "FK dailyStatId (CASCADE)"
    crs_DailyStat ||--|{ crs_DailyStatOperSummary : "FK dailyStatId (CASCADE)"
```

### 1.9 demo — Прочее (4 сущ.)

```mermaid
erDiagram
    %% DemoCustomer — Покупатель [3 атр.]
    demo_DemoCustomer {
        integer Id PK
    }
    %% DemoOrder — Заказ покупателя [4 атр.]
    demo_DemoOrder {
        integer Id PK
        integer CustomerId FK "Кто оформил заказ"
    }
    %% DemoOrderItem — Позиция заказа [4 атр.]
    demo_DemoOrderItem {
        integer Id PK
        integer OrderId FK
        integer ProductId FK "Какой товар"
    }
    %% DemoProduct — Товар в каталоге [4 атр.]
    demo_DemoProduct {
        integer Id PK
        varchar Code UK "Артикул (уникальный)"
    }
    demo_DemoCustomer ||--|{ demo_DemoOrder : "FK CustomerId"
    demo_DemoOrder ||--|{ demo_DemoOrderItem : "FK OrderId (CASCADE)"
    demo_DemoProduct ||--|{ demo_DemoOrderItem : "FK ProductId"
```

### 1.10 Мониторинг (pulse) — Логистика (вагоны/авто) (13 сущ.)

```mermaid
erDiagram
    %% OperatorOfRailcar — Оператор вагона [6 атр.]
    pulse_OperatorOfRailcar {
        bigint id PK "Идентификатор"
    }
    %% OwnerOfRailcar — Владелец вагона [6 атр.]
    pulse_OwnerOfRailcar {
        bigint id PK "Идентификатор"
    }
    %% Railcar — Вагон [18 атр.]
    pulse_Railcar {
        bigint id PK "Идентификатор"
    }
    %% RailcarHistory — История перемещений вагона [9 атр.]
    pulse_RailcarHistory {
        bigint id PK "Идентификатор"
        bigint railcarId FK
    }
    %% StationOfRailcar — Станция вагона [6 атр.]
    pulse_StationOfRailcar {
        bigint id PK "Идентификатор"
    }
    %% Trailer — Прицеп [8 атр.]
    pulse_Trailer {
        bigint id PK "Идентификатор"
        bigint vehicleMovementHistoryId FK
    }
    %% TrailerOfType — Прицеп (тип) [6 атр.]
    pulse_TrailerOfType {
        bigint id PK "Идентификатор"
    }
    %% TypeOfRailcar — Тип вагона [6 атр.]
    pulse_TypeOfRailcar {
        bigint id PK "Идентификатор"
    }
    %% Vehicle — Транспортное средство [8 атр.]
    pulse_Vehicle {
        bigint id PK "Идентификатор"
    }
    %% VehicleCarrierOrForwarder — Перевозчик / экспедитор [6 атр.]
    pulse_VehicleCarrierOrForwarder {
        bigint id PK "Идентификатор"
    }
    %% VehicleConsignee — Грузополучатель [6 атр.]
    pulse_VehicleConsignee {
        bigint id PK "Идентификатор"
    }
    %% VehicleMovementHistory — История движения ТС [13 атр.]
    pulse_VehicleMovementHistory {
        bigint id PK "Идентификатор"
        bigint vehicleId FK
    }
    %% VehicleOfModel — Модель ТС [6 атр.]
    pulse_VehicleOfModel {
        bigint id PK "Идентификатор"
    }
    pulse_Railcar ||--|{ pulse_RailcarHistory : "FK railcarId (CASCADE)"
    pulse_VehicleMovementHistory ||--|{ pulse_Trailer : "FK vehicleMovementHistoryId (CASCADE)"
    pulse_Vehicle ||--|{ pulse_VehicleMovementHistory : "FK vehicleId (CASCADE)"
```

### 1.11 Мониторинг (pulse) — Оборудование и оснастка (9 сущ.)

```mermaid
erDiagram
    %% AddEquipmentState — Состояние доп. оборудования (сигналы) [12 атр.]
    pulse_AddEquipmentState {
        bigint id PK "Идентификатор"
    }
    %% CraneConditionHistory — История состояния кранов [11 атр.]
    pulse_CraneConditionHistory {
        bigint id PK "Идентификатор"
    }
    %% EquipmentTotals — Итоги работы оборудования (смена) [21 атр.]
    pulse_EquipmentTotals {
        bigint id PK "Идентификатор"
    }
    %% TechnicalMetricRecord — Запись технических метрик [12 атр.]
    pulse_TechnicalMetricRecord {
        bigint id PK "Идентификатор группы полученных показателей"
        bigint workOperationId FK "Идентификатор рабочей операции"
    }
    %% TechnicalMetricValue — Значение технической метрики [14 атр.]
    pulse_TechnicalMetricValue {
        bigint id PK "Идентификатор значения показателя"
        bigint technicalMetricRecordId FK "Идентификатор группы полученных показателей"
    }
    %% ToolingGrindingJournal — Журнал шлифовки инструмента (валков) [17 атр.]
    pulse_ToolingGrindingJournal {
        bigint id PK "Идентификатор записи"
    }
    %% ToolingInstallRemovLog — Журнал установки/снятия оснастки [9 атр.]
    pulse_ToolingInstallRemovLog {
        bigint id PK "Идентификатор записи"
    }
    %% ToolingLocationJournal — Журнал перемещения оснастки [7 атр.]
    pulse_ToolingLocationJournal {
        bigint id PK "Идентификатор записи"
    }
    %% ToolingUsageJournal — Журнал наработки оснастки [9 атр.]
    pulse_ToolingUsageJournal {
        bigint id PK "Идентификатор записи"
    }
    pulse_TechnicalMetricRecord ||--|{ pulse_TechnicalMetricValue : "FK technicalMetricRecordId (CASCADE)"
    %% внешняя: pulse.TechnicalMetricRecord.coilId -> crs.Unit (рулон: coilId ~ unitKey ЕДИ)
```

### 1.12 Мониторинг (pulse) — Производство и операции (10 сущ.)

```mermaid
erDiagram
    %% CoilsOnSection — Рулоны на участке агрегата [6 атр.]
    pulse_CoilsOnSection {
        varchar sectionCode PK "Код участка агрегата"
        varchar coilId PK "Идентификатор рулона"
    }
    %% CurrentOperationOnSection — Текущая операция на участке [7 атр.]
    pulse_CurrentOperationOnSection {
        bigint id PK "Идентификатор операции"
    }
    %% GoodsTotals — Итоги выпуска продукции (смена) [10 атр.]
    pulse_GoodsTotals {
        bigint id PK "Идентификатор"
    }
    %% PerformanceOper — Операция производства (мониторинг) [6 атр.]
    pulse_PerformanceOper {
        bigint id PK "Идентификатор"
    }
    %% PerformanceOperSeq — Серия выполнения операции [11 атр.]
    pulse_PerformanceOperSeq {
        bigint id PK "Идентификатор"
        bigint performanceOperId FK
    }
    %% PerformanceOperSeqMaterial — Материал серии операции [24 атр.]
    pulse_PerformanceOperSeqMaterial {
        bigint id PK "Идентификатор"
        bigint performanceOperSeqId FK
    }
    %% SplitCoil — Разрез рулона [8 атр.]
    pulse_SplitCoil {
        bigint id PK "Идентификатор записи"
        bigint workOperationId FK "Идентификатор рабочей операции"
    }
    %% VshmDocument — Документ ВШМ (журнал смены) [8 атр.]
    pulse_VshmDocument {
        bigint docNumber PK "Номер документа"
    }
    %% VshmDocumentSpecification — Позиция спецификации ВШМ [20 атр.]
    pulse_VshmDocumentSpecification {
        bigint docSpecificationId PK "Идентификатор спецификации документа"
        bigint vshmDocNum FK "Номер документа"
    }
    %% WorkOperation — Рабочая операция (прокатка рулона) [12 атр.]
    pulse_WorkOperation {
        bigint id PK "Идентификатор рабочей операции"
    }
    pulse_PerformanceOper ||--|{ pulse_PerformanceOperSeq : "FK performanceOperId (CASCADE)"
    pulse_PerformanceOperSeq ||--|{ pulse_PerformanceOperSeqMaterial : "FK performanceOperSeqId (CASCADE)"
    pulse_WorkOperation ||--|{ pulse_SplitCoil : "FK workOperationId (CASCADE)"
    pulse_VshmDocument ||--|{ pulse_VshmDocumentSpecification : "FK vshmDocNum (CASCADE)"
    %% внешняя: pulse.PerformanceOperSeqMaterial.pmdlMaterialCode -> crs.Material (код материала операции из справочника ЕДИС/PMDL)
    %% внешняя: pulse.WorkOperation.equipmentCode -> crs.RefAggregate (агрегат: единый код оборудования)
    %% внешняя: pulse.WorkOperation.coilId -> crs.Unit (рулон: coilId мониторинга ~ unitKey ЕДИ ЦХП)
    %% внешняя: qual.TechnologicalProtocol.coilId -> qual.TechnologicalProtocol (техпротокол качества привязан к прокатке рулона)
    %% внешняя: pulse.PerformanceOperSeqMaterial.orderNumber -> schedule.OrderProduction (материал операции мониторинга ведётся по заказу)
```

### 1.13 Мониторинг (pulse) — Простаи и ППР (7 сущ.)

```mermaid
erDiagram
    %% CraneFactDowntime — Фактический простой крана [16 атр.]
    pulse_CraneFactDowntime {
        bigint id PK "Идентификатор"
        bigint cranePprDowntimeId FK
    }
    %% CranePPRDowntime — Простой крана под ППР [11 атр.]
    pulse_CranePPRDowntime {
        bigint id PK "Идентификатор"
        bigint cranePlanPPRId FK
    }
    %% CranePPRJournal — Журнал ППР кранов [10 атр.]
    pulse_CranePPRJournal {
        bigint id PK "Идентификатор"
        bigint cranePPRDowntimeId FK
        bigint previousStatusId FK
    }
    %% CranePPRPlan — План ППР кранов [13 атр.]
    pulse_CranePPRPlan {
        bigint id PK "Идентификатор"
        bigint factDowntimeId FK
    }
    %% Downtime — Факт простоя оборудования [24 атр.]
    pulse_Downtime {
        bigint id PK "Идентификатор простоя"
        bigint downtimeApcsId FK "Идентификатор простоя из АСУ ТП"
        bigint plannedDowntimeId FK "Идентификатор планируемого простоя"
    }
    %% DowntimeAPCS — Простой по данным АPCS [13 атр.]
    pulse_DowntimeAPCS {
        bigint id PK "Идентификатор записи"
    }
    %% PlannedDowntime — Плановый простой [19 атр.]
    pulse_PlannedDowntime {
        bigint id PK "Идентификатор планируемого простоя"
    }
    pulse_CranePPRDowntime ||--|{ pulse_CraneFactDowntime : "FK cranePprDowntimeId (CASCADE)"
    pulse_CranePPRPlan ||--|{ pulse_CranePPRDowntime : "FK cranePlanPPRId (SET NULL)"
    pulse_CranePPRDowntime ||--|{ pulse_CranePPRJournal : "FK cranePPRDowntimeId (CASCADE)"
    pulse_CranePPRJournal ||--|{ pulse_CranePPRJournal : "FK previousStatusId (SET NULL)"
    pulse_CraneFactDowntime ||--|{ pulse_CranePPRPlan : "FK factDowntimeId (SET NULL)"
    pulse_DowntimeAPCS ||--|{ pulse_Downtime : "FK downtimeApcsId (RESTRICT)"
    pulse_PlannedDowntime ||--|{ pulse_Downtime : "FK plannedDowntimeId"
    %% внешняя: pulse.Downtime.equipmentCode -> crs.RefAggregate (агрегат: единый код оборудования)
```

### 1.14 Мониторинг (pulse) — Служебное (1 сущ.)

```mermaid
erDiagram
    %% FileInfo — Файл (вложение) [11 атр.]
    pulse_FileInfo {
        uuid id PK "Идентификатор"
    }
```

### 1.15 Качество (qual) — Единицы и операции качества (4 сущ.)

```mermaid
erDiagram
    %% QualOper — Операция контроля качества [22 атр.]
    qual_QualOper {
        bigint id PK "Идентификатор"
    }
    %% QualUnit — Единица качества (рулон в контуре УК) [29 атр.]
    qual_QualUnit {
        bigint id PK "Идентификатор"
        bigint opProdId FK
        bigint opIngrId FK
        bigint qualUnitBatchId FK
    }
    %% QualUnitAttr — Атрибут единицы качества [13 атр.]
    qual_QualUnitAttr {
        bigint id PK "Идентификатор"
        bigint qualUnitId FK
    }
    %% QualUnitBatch — Партия единиц качества [14 атр.]
    qual_QualUnitBatch {
        bigint id PK "Идентификатор"
    }
    qual_QualOper ||--|{ qual_QualUnit : "FK opIngrId"
    qual_QualOper ||--|{ qual_QualUnit : "FK opProdId (CASCADE)"
    qual_QualUnitBatch ||--|{ qual_QualUnit : "FK qualUnitBatchId"
    qual_QualUnit ||--|{ qual_QualUnitAttr : "FK qualUnitId (CASCADE)"
    %% внешняя: qual.QualUnit.unitId -> crs.Unit (qual хранит id единицы хранения (ЕДИ) из ЦХП)
    %% внешняя: qual.QualUnit.pmdlMaterialCode -> crs.Material (код материала из общего справочника ЕДИС/PMDL)
    %% внешняя: qual.QualUnitBatch.pmdlMaterialCode -> crs.Material (код материала партии из ЕДИС/PMDL)
    %% внешняя: qual.QualOper.pmdlOperCode -> crs.Oper (код производственной операции из ЦХП)
    %% внешняя: qual.QualUnit.customerOrderNum -> schedule.OrderClient (заказ клиента у единицы качества)
```

### 1.16 Качество (qual) — Контроль качества (УК) (3 сущ.)

```mermaid
erDiagram
    %% ControlUnit — Юнит контроля качества (УК) [61 атр.]
    qual_ControlUnit {
        bigint id PK "Идентификатор"
        bigint qualUnitId FK
    }
    %% ControlUnitDefect — Дефект при контроле [20 атр.]
    qual_ControlUnitDefect {
        bigint id PK "Идентификатор"
        bigint controlUnitId FK
    }
    %% UnitAttest — Аттестация ЕДИ (перемаркировка) [27 атр.]
    qual_UnitAttest {
        bigint id PK "Идентификатор"
        bigint qualUnitId FK
        bigint sampleId FK
        bigint controlUnitId FK
    }
    qual_ControlUnit ||--|{ qual_ControlUnitDefect : "FK controlUnitId (CASCADE)"
    qual_ControlUnit ||--|{ qual_UnitAttest : "FK controlUnitId (CASCADE)"
    %% внешняя: qual.UnitAttest.customerOrderNum -> schedule.OrderClient (перемаркировка ЕДИ под новый заказ клиента)
```

### 1.17 Качество (qual) — Лаборатория: пробы и требования (7 сущ.)

```mermaid
erDiagram
    %% Instruction — Инструкция (методика) [10 атр.]
    qual_Instruction {
        bigint id PK "Идентификатор"
    }
    %% Req — Заявка/требование на испытания (задание лаборатории) [17 атр.]
    qual_Req {
        bigint id PK "Идентификатор"
    }
    %% ReqTest — Испытание требования [11 атр.]
    qual_ReqTest {
        bigint id PK "Идентификатор"
        bigint groupId FK
    }
    %% ReqTestGroup — Группа испытаний [12 атр.]
    qual_ReqTestGroup {
        bigint id PK "Идентификатор"
        bigint reqId FK
        bigint sampleId FK
    }
    %% ReqTestResult — Результат испытания [21 атр.]
    qual_ReqTestResult {
        bigint id PK "Идентификатор"
        bigint reqTestId FK
        bigint samplePartId FK
    }
    %% Sample — Проба [26 атр.]
    qual_Sample {
        bigint id PK "Идентификатор"
        bigint reqId FK
        bigint qualUnitBatchId FK
        bigint qualUnitId FK
    }
    %% SamplePart — Часть пробы [8 атр.]
    qual_SamplePart {
        bigint id PK "Идентификатор"
        bigint sampleId FK
        bigint qualUnitId FK
    }
    qual_ReqTestGroup ||--|{ qual_ReqTest : "FK groupId (CASCADE)"
    qual_Req ||--|{ qual_ReqTestGroup : "FK reqId (CASCADE)"
    qual_Sample ||--|{ qual_ReqTestGroup : "FK sampleId"
    qual_ReqTest ||--|{ qual_ReqTestResult : "FK reqTestId (CASCADE)"
    qual_SamplePart ||--|{ qual_ReqTestResult : "FK samplePartId (CASCADE)"
    qual_Req ||--|{ qual_Sample : "FK reqId"
    qual_Sample ||--|{ qual_SamplePart : "FK sampleId (CASCADE)"
```

### 1.18 Качество (qual) — Сертификаты качества (7 сущ.)

```mermaid
erDiagram
    %% Cert — Сертификат качества [42 атр.]
    qual_Cert {
        bigint id PK "Идентификатор"
        bigint parentCertId FK
    }
    %% CertAdditionalRequirement — Доп. требование сертификата [8 атр.]
    qual_CertAdditionalRequirement {
        bigint id PK "Идентификатор"
        bigint certId FK
    }
    %% CertChem — Химия в сертификате [7 атр.]
    qual_CertChem {
        bigint id PK "Идентификатор"
        bigint certId FK
    }
    %% CertHistory — История сертификата [10 атр.]
    qual_CertHistory {
        bigint id PK "Идентификатор"
        bigint certId FK
    }
    %% CertMech — Мех. свойства в сертификате [14 атр.]
    qual_CertMech {
        bigint id PK "Идентификатор"
        bigint certId FK
        bigint certPosId FK
    }
    %% CertPos — Позиция сертификата (рулон/партия) [24 атр.]
    qual_CertPos {
        bigint id PK "Идентификатор"
        bigint certId FK
        bigint unitAttestId FK
    }
    %% CertTest — Испытания сертификата [14 атр.]
    qual_CertTest {
        bigint id PK "Идентификатор"
        bigint certId FK
        bigint chemId FK
        bigint mechId FK
    }
    qual_Cert ||--|{ qual_Cert : "FK parentCertId (RESTRICT)"
    qual_Cert ||--|{ qual_CertAdditionalRequirement : "FK certId (CASCADE)"
    qual_Cert ||--|{ qual_CertChem : "FK certId (CASCADE)"
    qual_Cert ||--|{ qual_CertHistory : "FK certId (CASCADE)"
    qual_CertPos ||--|{ qual_CertMech : "FK certPosId (CASCADE)"
    qual_Cert ||--|{ qual_CertMech : "FK certId (CASCADE)"
    qual_Cert ||--|{ qual_CertPos : "FK certId (CASCADE)"
    qual_CertChem ||--|{ qual_CertTest : "FK chemId"
    qual_CertMech ||--|{ qual_CertTest : "FK mechId"
    qual_Cert ||--|{ qual_CertTest : "FK certId (CASCADE)"
    %% внешняя: schedule.PackingList.qualityCertificateId -> schedule.PackingList (упаковочный лист ссылается на сертификат качества)
    %% внешняя: schedule.QualityCertificateStub.number -> schedule.QualityCertificateStub (заглушка сертификата в графиковании: номер сертификата качества)
    %% внешняя: qual.Cert.customerOrderNumber -> schedule.OrderClient (номер заказа клиента в сертификате)
    %% внешняя: qual.Cert.productionOrderNumber -> schedule.OrderProduction (номер производственного заказа в сертификате)
```

### 1.19 Качество (qual) — Служебное (2 сущ.)

```mermaid
erDiagram
    %% FileInfo — Файл (вложение) [15 атр.]
    qual_FileInfo {
        uuid id PK "Идентификатор записи"
    }
    %% XTranLog — Журнал распределённых транзакций [6 атр.]
    qual_XTranLog {
        bigint id PK "Идентификатор"
    }
```

### 1.20 Качество (qual) — Технологические протоколы (4 сущ.)

```mermaid
erDiagram
    %% TechnologicalPeriod — Технологический период [9 атр.]
    qual_TechnologicalPeriod {
        bigint id PK "Идентификатор"
        bigint technologicalProtocolId FK
    }
    %% TechnologicalProtocol — Технологический протокол [21 атр.]
    qual_TechnologicalProtocol {
        bigint id PK "Идентификатор"
        bigint qualOperId FK
        bigint qualUnitId FK
    }
    %% TechnologicalProtocolChangeLog — Изменения техпротокола [10 атр.]
    qual_TechnologicalProtocolChangeLog {
        bigint id PK "Идентификатор"
        bigint technologicalProtocolId FK
    }
    %% TechnologicalProtocolParameter — Параметр техпротокола [23 атр.]
    qual_TechnologicalProtocolParameter {
        bigint id PK "Идентификатор"
        bigint technologicalProtocolId FK
        bigint technologicalPeriodId FK
    }
    qual_TechnologicalProtocol ||--|{ qual_TechnologicalPeriod : "FK technologicalProtocolId (CASCADE)"
    qual_TechnologicalProtocol ||--|{ qual_TechnologicalProtocolChangeLog : "FK technologicalProtocolId (CASCADE)"
    qual_TechnologicalPeriod ||--|{ qual_TechnologicalProtocolParameter : "FK technologicalPeriodId (CASCADE)"
    qual_TechnologicalProtocol ||--|{ qual_TechnologicalProtocolParameter : "FK technologicalProtocolId (CASCADE)"
    %% внешняя: qual.TechnologicalProtocol.coilId -> pulse.WorkOperation (техпротокол качества привязан к прокатке рулона)
```

### 1.21 Графикование (schedule) — Заказы (11 сущ.)

```mermaid
erDiagram
    %% CustomerOrder — Заказ клиента (ERP) [21 атр.]
    schedule_CustomerOrder {
        bigint id PK "Идентификатор"
    }
    %% CustomerOrderItem — Позиция заказа клиента [29 атр.]
    schedule_CustomerOrderItem {
        bigint id PK "Идентификатор"
        bigint orderClientId FK
    }
    %% OrderClient — Заказ клиента (внутр.) [21 атр.]
    schedule_OrderClient {
        bigint id PK "Идентификатор"
    }
    %% OrderClientProduct — Продукция заказа клиента [31 атр.]
    schedule_OrderClientProduct {
        bigint id PK "Идентификатор"
        bigint orderClientId FK
    }
    %% OrderProduction — Производственный заказ [15 атр.]
    schedule_OrderProduction {
        bigint id PK "Идентификатор"
        bigint customerOrderId FK
    }
    %% OrderProductionProduct — Продукция производственного заказа [28 атр.]
    schedule_OrderProductionProduct {
        bigint id PK "Идентификатор"
        bigint orderProductionId FK
    }
    %% OrderProductionStage — Стадия производственного заказа [18 атр.]
    schedule_OrderProductionStage {
        bigint id PK "Идентификатор"
        bigint orderProductionId FK
    }
    %% OutputMaterial — Выходной материал стадии [25 атр.]
    schedule_OutputMaterial {
        bigint id PK "Идентификатор"
        bigint orderProductionStageId FK
    }
    %% ProvisionMaterialAndWork — Обеспечение материалом/работами [15 атр.]
    schedule_ProvisionMaterialAndWork {
        bigint id PK "Идентификатор"
        bigint orderProductionStageId FK
    }
    %% TypeWorkCenter — Тип рабочего центра стадии [14 атр.]
    schedule_TypeWorkCenter {
        bigint id PK "Идентификатор"
        bigint orderProductionStageId FK
    }
    %% WasteMaterial — Отходной материал [12 атр.]
    schedule_WasteMaterial {
        bigint id PK "Идентификатор"
        bigint orderProductionStageId FK
    }
    schedule_CustomerOrder ||--|{ schedule_CustomerOrderItem : "FK orderClientId (CASCADE)"
    schedule_OrderClient ||--|{ schedule_OrderClientProduct : "FK orderClientId (CASCADE)"
    schedule_CustomerOrder ||--|{ schedule_OrderProduction : "FK customerOrderId"
    schedule_OrderProduction ||--|{ schedule_OrderProductionProduct : "FK orderProductionId (CASCADE)"
    schedule_OrderProduction ||--|{ schedule_OrderProductionStage : "FK orderProductionId (CASCADE)"
    schedule_OrderProductionStage ||--|{ schedule_OutputMaterial : "FK orderProductionStageId (CASCADE)"
    schedule_OrderProductionStage ||--|{ schedule_ProvisionMaterialAndWork : "FK orderProductionStageId (CASCADE)"
    schedule_OrderProductionStage ||--|{ schedule_TypeWorkCenter : "FK orderProductionStageId (CASCADE)"
    schedule_OrderProductionStage ||--|{ schedule_WasteMaterial : "FK orderProductionStageId (CASCADE)"
    %% внешняя: qual.Cert.customerOrderNumber -> qual.Cert (номер заказа клиента в сертификате)
    %% внешняя: qual.Cert.productionOrderNumber -> qual.Cert (номер производственного заказа в сертификате)
    %% внешняя: qual.QualUnit.customerOrderNum -> qual.QualUnit (заказ клиента у единицы качества)
    %% внешняя: qual.UnitAttest.customerOrderNum -> qual.UnitAttest (перемаркировка ЕДИ под новый заказ клиента)
    %% внешняя: pulse.PerformanceOperSeqMaterial.orderNumber -> pulse.PerformanceOperSeqMaterial (материал операции мониторинга ведётся по заказу)
```

### 1.22 Графикование (schedule) — Отгрузка (15 сущ.)

```mermaid
erDiagram
    %% PackingList — Упаковочный лист [28 атр.]
    schedule_PackingList {
        bigint id PK "Идентификатор"
        bigint shippingOrderId FK
        bigint shippingOrderPositionId FK
        bigint transportAssignmentPosId FK
        bigint transportAssignmentId FK
    }
    %% PackingListLineageBackfillReport — Отчёт восстановления lineage у. листов [7 атр.]
    schedule_PackingListLineageBackfillReport {
        bigint id PK "Идентификатор"
    }
    %% PackingListPosition — Позиция упаковочного листа [9 атр.]
    schedule_PackingListPosition {
        bigint id PK "Идентификатор"
        bigint packingListId FK
    }
    %% PositionShiftShippingAssignment — Позиция задания отгрузки в смену [16 атр.]
    schedule_PositionShiftShippingAssignment {
        bigint id PK "Идентификатор"
        bigint idShiftShippingAssignment FK
    }
    %% QualityCertificateStub — Заглушка сертификата качества [7 атр.]
    schedule_QualityCertificateStub {
        bigint id PK "Идентификатор"
    }
    %% SelectedRoll — Отобранный рулон под отгрузку [11 атр.]
    schedule_SelectedRoll {
        bigint id PK "Идентификатор"
        bigint orderClientId FK
        bigint transportAssignmentId FK
    }
    %% ShiftShipment — Отгрузка смены [11 атр.]
    schedule_ShiftShipment {
        bigint id PK "Идентификатор"
        bigint idPositionShiftShippingAssignment FK
    }
    %% ShiftShippingAssignment — Задание отгрузки в смену [10 атр.]
    schedule_ShiftShippingAssignment {
        bigint id PK "Идентификатор"
    }
    %% ShipmentQtyByDate — Объём отгрузки по датам [9 атр.]
    schedule_ShipmentQtyByDate {
        bigint id PK "Идентификатор"
        bigint idShippingItem FK
    }
    %% ShippingItem — Позиция графика отгрузки [20 атр.]
    schedule_ShippingItem {
        bigint id PK "Идентификатор"
        bigint idShippingSchedule FK
    }
    %% ShippingOrder — Наряд на отгрузку [25 атр.]
    schedule_ShippingOrder {
        bigint id PK "Идентификатор"
        bigint transportAssignmentId FK
    }
    %% ShippingOrderPosition — Позиция наряда на отгрузку [13 атр.]
    schedule_ShippingOrderPosition {
        bigint id PK "Идентификатор"
        bigint shippingOrderId FK
        bigint transportAssignmentId FK
    }
    %% ShippingSchedule — График отгрузки [7 атр.]
    schedule_ShippingSchedule {
        bigint id PK "Идентификатор"
    }
    %% TransportAssignment — Транспортная накладная (задание) [38 атр.]
    schedule_TransportAssignment {
        bigint id PK "Идентификатор"
    }
    %% TransportAssignmentPos — Позиция транспортной накладной [29 атр.]
    schedule_TransportAssignmentPos {
        bigint id PK "Идентификатор"
        bigint shippingOrderId FK
        bigint transportAssignmentId FK
    }
    schedule_ShippingOrderPosition ||--|{ schedule_PackingList : "FK shippingOrderPositionId (CASCADE)"
    schedule_ShippingOrder ||--|{ schedule_PackingList : "FK shippingOrderId (CASCADE)"
    schedule_TransportAssignmentPos ||--|{ schedule_PackingList : "FK transportAssignmentPosId (CASCADE)"
    schedule_TransportAssignment ||--|{ schedule_PackingList : "FK transportAssignmentId (CASCADE)"
    schedule_PackingList ||--|{ schedule_PackingListPosition : "FK packingListId (CASCADE)"
    schedule_ShiftShippingAssignment ||--|{ schedule_PositionShiftShippingAssignment : "FK idShiftShippingAssignment (CASCADE)"
    schedule_TransportAssignment ||--|{ schedule_SelectedRoll : "FK transportAssignmentId (CASCADE)"
    schedule_PositionShiftShippingAssignment ||--|{ schedule_ShiftShipment : "FK idPositionShiftShippingAssignment (CASCADE)"
    schedule_ShippingItem ||--|{ schedule_ShipmentQtyByDate : "FK idShippingItem (CASCADE)"
    schedule_ShippingSchedule ||--|{ schedule_ShippingItem : "FK idShippingSchedule (CASCADE)"
    schedule_TransportAssignment ||--|{ schedule_ShippingOrder : "FK transportAssignmentId (CASCADE)"
    schedule_ShippingOrder ||--|{ schedule_ShippingOrderPosition : "FK shippingOrderId (CASCADE)"
    schedule_TransportAssignment ||--|{ schedule_ShippingOrderPosition : "FK transportAssignmentId (CASCADE)"
    schedule_ShippingOrder ||--|{ schedule_TransportAssignmentPos : "FK shippingOrderId"
    schedule_TransportAssignment ||--|{ schedule_TransportAssignmentPos : "FK transportAssignmentId (CASCADE)"
    %% внешняя: schedule.PackingList.qualityCertificateId -> qual.Cert (упаковочный лист ссылается на сертификат качества)
    %% внешняя: schedule.QualityCertificateStub.number -> qual.Cert (заглушка сертификата в графиковании: номер сертификата качества)
```

### 1.23 Графикование (schedule) — Планирование производства (15 сущ.)

```mermaid
erDiagram
    %% AggregateAssignment — Назначение на агрегат (суточное) [18 атр.]
    schedule_AggregateAssignment {
        bigint id PK "Идентификатор"
        bigint dailyAggregatePlanId FK
    }
    %% AggregationMount — Агрегатная привязка (накопитель) [12 атр.]
    schedule_AggregationMount {
        bigint id PK "Идентификатор"
        bigint documentAggregationId FK
    }
    %% ChangeLog — Журнал изменений плана [9 атр.]
    schedule_ChangeLog {
        bigint id PK "Идентификатор"
        bigint elementId FK
    }
    %% ChangeLogElement — Элемент журнала изменений [7 атр.]
    schedule_ChangeLogElement {
        bigint id PK "Идентификатор"
    }
    %% ChangeLogElementAction — Действие над элементом изменений [7 атр.]
    schedule_ChangeLogElementAction {
        bigint id PK "Идентификатор"
        bigint elementId FK
    }
    %% ChangeLogParam — Параметр журнала изменений [9 атр.]
    schedule_ChangeLogParam {
        bigint id PK "Идентификатор"
        bigint changeLogId FK
    }
    %% DailyAggregatePlan — Суточный план по агрегату [8 атр.]
    schedule_DailyAggregatePlan {
        bigint id PK "Идентификатор"
        bigint dailyOrderVolumePlanId FK
    }
    %% DailyOrderVolumePlan — Суточный план объёма заказов [11 атр.]
    schedule_DailyOrderVolumePlan {
        bigint id PK "Идентификатор"
    }
    %% DocumentAggregation — Документ агрегирования [13 атр.]
    schedule_DocumentAggregation {
        bigint id PK "Идентификатор"
        bigint aggregationPlanId FK
    }
    %% MonthlyProductionSchedule — Месячный план производства [10 атр.]
    schedule_MonthlyProductionSchedule {
        bigint id PK "Идентификатор"
    }
    %% MonthlyProductionScheduleItem — Позиция месячного плана [11 атр.]
    schedule_MonthlyProductionScheduleItem {
        bigint id PK "Идентификатор"
        bigint monthlyProductionScheduleId FK
    }
    %% MountPosition — Позиция агрегатной привязки [17 атр.]
    schedule_MountPosition {
        bigint id PK "Идентификатор"
        bigint mountId FK
        bigint documentId FK
        bigint planTaskId FK
    }
    %% MountTransfer — Передача агрегатной привязки [7 атр.]
    schedule_MountTransfer {
        bigint id PK "Идентификатор"
        bigint mountPositionId FK
    }
    %% PTCParameter — Параметр ПТС [13 атр.]
    schedule_PTCParameter {
        bigint id PK "Идентификатор"
        bigint mountPositionId FK
    }
    %% ProductionQuantityByDate — Выпуск по датам (план/факт) [8 атр.]
    schedule_ProductionQuantityByDate {
        bigint id PK "Идентификатор"
        bigint monthlyProductionScheduleItemId FK
    }
    schedule_DailyAggregatePlan ||--|{ schedule_AggregateAssignment : "FK dailyAggregatePlanId (CASCADE)"
    schedule_DocumentAggregation ||--|{ schedule_AggregationMount : "FK documentAggregationId (CASCADE)"
    schedule_ChangeLogElement ||--|{ schedule_ChangeLog : "FK elementId (CASCADE)"
    schedule_ChangeLogElement ||--|{ schedule_ChangeLogElementAction : "FK elementId (CASCADE)"
    schedule_ChangeLog ||--|{ schedule_ChangeLogParam : "FK changeLogId (CASCADE)"
    schedule_DailyOrderVolumePlan ||--|{ schedule_DailyAggregatePlan : "FK dailyOrderVolumePlanId (CASCADE)"
    schedule_DailyAggregatePlan ||--|{ schedule_DocumentAggregation : "FK aggregationPlanId (CASCADE)"
    schedule_MonthlyProductionSchedule ||--|{ schedule_MonthlyProductionScheduleItem : "FK monthlyProductionScheduleId (CASCADE)"
    schedule_AggregateAssignment ||--|{ schedule_MountPosition : "FK planTaskId (CASCADE)"
    schedule_AggregationMount ||--|{ schedule_MountPosition : "FK mountId (CASCADE)"
    schedule_DocumentAggregation ||--|{ schedule_MountPosition : "FK documentId (CASCADE)"
    schedule_MountPosition ||--|{ schedule_MountTransfer : "FK mountPositionId"
    schedule_MountPosition ||--|{ schedule_PTCParameter : "FK mountPositionId (CASCADE)"
    schedule_MonthlyProductionScheduleItem ||--|{ schedule_ProductionQuantityByDate : "FK monthlyProductionScheduleItemId (CASCADE)"
    %% внешняя: schedule.DailyAggregatePlan.equipmentCode -> crs.RefAggregate (агрегат суточного плана — из справочника оборудования)
    %% внешняя: schedule.MonthlyProductionScheduleItem.equipmentCode -> crs.RefAggregate (агрегат позиции месячного плана)
    %% внешняя: crs.ReturnedWaste.productionStageNum -> crs.ReturnedWaste (стадия производства возвратных отходов ↔ назначение на агрегат)
```

### 1.24 Графикование (schedule) — Служебное (1 сущ.)

```mermaid
erDiagram
    %% FileInfo — Файл (вложение) [15 атр.]
    schedule_FileInfo {
        uuid id PK "Идентификатор записи"
    }
```

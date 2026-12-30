-- Пример дампа НЕЙТРАЛЬНОЙ предметной области (демо, не реальный проект).
-- Нужен, чтобы показать: Entity Map не привязан ни к какому проекту —
-- на карте появляется ровно то, что лежит в дампе. Подсистема = имя файла
-- (demo_dump.sql -> подсистема "demo"), она получит собственный цвет.
-- Этот файл можно удалить или заменить своими дампами — карта перестроится.

CREATE TABLE public."DemoCustomer" (
    "Id" integer NOT NULL,
    "Name" character varying(128) NOT NULL,
    "Email" character varying(256)
);

CREATE TABLE public."DemoProduct" (
    "Id" integer NOT NULL,
    "Code" character varying(32) NOT NULL,
    "Title" text,
    "Price" numeric(12,2) DEFAULT 0 NOT NULL
);

CREATE TABLE public."DemoOrder" (
    "Id" integer NOT NULL,
    "CustomerId" integer NOT NULL,
    "CreatedAt" timestamp with time zone DEFAULT now() NOT NULL,
    "Status" character varying(16) DEFAULT 'NEW' NOT NULL
);

CREATE TABLE public."DemoOrderItem" (
    "Id" integer NOT NULL,
    "OrderId" integer NOT NULL,
    "ProductId" integer NOT NULL,
    "Qty" integer DEFAULT 1 NOT NULL
);

ALTER TABLE ONLY public."DemoCustomer"
    ADD CONSTRAINT "PK_DemoCustomer" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."DemoProduct"
    ADD CONSTRAINT "PK_DemoProduct" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."DemoProduct"
    ADD CONSTRAINT "UQ_DemoProduct_Code" UNIQUE ("Code");

ALTER TABLE ONLY public."DemoOrder"
    ADD CONSTRAINT "PK_DemoOrder" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."DemoOrderItem"
    ADD CONSTRAINT "PK_DemoOrderItem" PRIMARY KEY ("Id");

ALTER TABLE ONLY public."DemoOrder"
    ADD CONSTRAINT "FK_DemoOrder_Customer" FOREIGN KEY ("CustomerId") REFERENCES public."DemoCustomer" ("Id");

ALTER TABLE ONLY public."DemoOrderItem"
    ADD CONSTRAINT "FK_DemoOrderItem_Order" FOREIGN KEY ("OrderId") REFERENCES public."DemoOrder" ("Id") ON DELETE CASCADE;

ALTER TABLE ONLY public."DemoOrderItem"
    ADD CONSTRAINT "FK_DemoOrderItem_Product" FOREIGN KEY ("ProductId") REFERENCES public."DemoProduct" ("Id");

COMMENT ON TABLE public."DemoCustomer" IS 'Покупатель';
COMMENT ON TABLE public."DemoProduct" IS 'Товар в каталоге';
COMMENT ON TABLE public."DemoOrder" IS 'Заказ покупателя';
COMMENT ON TABLE public."DemoOrderItem" IS 'Позиция заказа';
COMMENT ON COLUMN public."DemoOrder"."CustomerId" IS 'Кто оформил заказ';
COMMENT ON COLUMN public."DemoOrderItem"."ProductId" IS 'Какой товар';
COMMENT ON COLUMN public."DemoProduct"."Code" IS 'Артикул (уникальный)';

-- CreateEnum
CREATE TYPE "UserRole" AS ENUM ('admin', 'owner', 'attendant', 'customer', 'local_manager');

-- CreateEnum
CREATE TYPE "AddressType" AS ENUM ('residential', 'commercial', 'billing', 'delivery', 'event_venue');

-- CreateEnum
CREATE TYPE "ContactType" AS ENUM ('mobile', 'whatsapp', 'landline', 'email', 'instagram', 'facebook');

-- CreateEnum
CREATE TYPE "ProductStatus" AS ENUM ('available', 'reserved', 'rented', 'laundry', 'maintenance', 'transferring', 'discarded');

-- CreateEnum
CREATE TYPE "ProductLogAction" AS ENUM ('sent_to_laundry', 'returned_from_laundry', 'sent_to_repair', 'returned_from_repair', 'damaged');

-- CreateEnum
CREATE TYPE "TransferStatus" AS ENUM ('active', 'completed', 'cancelled');

-- CreateEnum
CREATE TYPE "BannerButtonVariant" AS ENUM ('primary', 'outline', 'ghost');

-- CreateEnum
CREATE TYPE "BannerOverlayPosition" AS ENUM ('left', 'center', 'right');

-- CreateEnum
CREATE TYPE "RentalDeliveryType" AS ENUM ('pickup_store', 'delivery', 'shipping');

-- CreateEnum
CREATE TYPE "RentalStatus" AS ENUM ('budget', 'reserved', 'picked_up', 'returned', 'late', 'cancelled');

-- CreateEnum
CREATE TYPE "InstallmentStatus" AS ENUM ('pending', 'partially_paid', 'paid', 'overdue', 'cancelled');

-- CreateEnum
CREATE TYPE "InstallmentType" AS ENUM ('installment', 'penalty');

-- CreateEnum
CREATE TYPE "PaymentType" AS ENUM ('entry', 'installment', 'spontaneous', 'pickup_balance');

-- CreateEnum
CREATE TYPE "PaymentMethod" AS ENUM ('cash', 'credit_card', 'debit_card', 'pix', 'bank_transfer');

-- CreateEnum
CREATE TYPE "PaymentStatus" AS ENUM ('confirmed', 'cancelled');

-- CreateEnum
CREATE TYPE "DeliveryStatus" AS ENUM ('pending', 'sent', 'failed');

-- CreateEnum
CREATE TYPE "ContractStatus" AS ENUM ('draft', 'pending_signature', 'signed', 'cancelled');

-- CreateTable
CREATE TABLE "stores" (
    "id" TEXT NOT NULL,
    "name" VARCHAR(255) NOT NULL,
    "cnpj" VARCHAR(18),
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "owner_name" VARCHAR(255),
    "owner_cpf" VARCHAR(14),
    "owner_signature" TEXT,
    "created_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "stores_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "users" (
    "id" TEXT NOT NULL,
    "name" VARCHAR(255) NOT NULL,
    "email" VARCHAR(255) NOT NULL,
    "password" VARCHAR(255) NOT NULL,
    "role" "UserRole" NOT NULL DEFAULT 'customer',
    "store_id" TEXT,
    "is_active" BOOLEAN DEFAULT true,
    "must_change_password" BOOLEAN DEFAULT true,
    "password_reset_token" VARCHAR(255),
    "password_reset_expires" TIMESTAMP(6),
    "created_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,
    "deleted_at" TIMESTAMP(6),
    "avatar" VARCHAR(255),

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "customers" (
    "id" TEXT NOT NULL,
    "user_id" TEXT,
    "store_id" TEXT,
    "name" VARCHAR(255) NOT NULL,
    "rg" VARCHAR(12),
    "cpf" VARCHAR(14),
    "birth_date" DATE,
    "measurements" JSONB,
    "notes" TEXT,
    "created_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,
    "is_active" BOOLEAN DEFAULT true,
    "deleted_at" TIMESTAMP(6),

    CONSTRAINT "customers_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "addresses" (
    "id" TEXT NOT NULL,
    "customer_id" TEXT,
    "store_id" TEXT,
    "type" "AddressType" NOT NULL DEFAULT 'residential',
    "label" VARCHAR(50),
    "zip_code" VARCHAR(10) NOT NULL,
    "street" VARCHAR(255) NOT NULL,
    "number" VARCHAR(20) NOT NULL,
    "complement" VARCHAR(100),
    "neighborhood" VARCHAR(100),
    "city" VARCHAR(100) NOT NULL,
    "state" CHAR(2) NOT NULL,
    "is_default" BOOLEAN DEFAULT false,
    "created_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "addresses_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "contacts" (
    "id" TEXT NOT NULL,
    "customer_id" TEXT,
    "store_id" TEXT,
    "type" "ContactType" NOT NULL DEFAULT 'whatsapp',
    "value" VARCHAR(255) NOT NULL,
    "is_primary" BOOLEAN DEFAULT false,
    "created_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "contacts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "categories" (
    "id" TEXT NOT NULL,
    "parent_id" TEXT,
    "name" VARCHAR(100) NOT NULL,
    "description" TEXT,
    "created_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "categories_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "collections" (
    "id" TEXT NOT NULL,
    "store_id" TEXT NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "slug" VARCHAR(120) NOT NULL,
    "description" TEXT,
    "cover_image_url" VARCHAR(255),
    "position" INTEGER DEFAULT 0,
    "is_active" BOOLEAN DEFAULT true,
    "start_at" TIMESTAMP(6),
    "end_at" TIMESTAMP(6),
    "created_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "collections_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "products" (
    "id" TEXT NOT NULL,
    "store_id" TEXT NOT NULL,
    "category_id" TEXT,
    "code" VARCHAR(50) NOT NULL,
    "name" VARCHAR(255) NOT NULL,
    "description" TEXT,
    "size" VARCHAR(10),
    "color" VARCHAR(50),
    "brand" VARCHAR(100),
    "purchase_price" DECIMAL(10,2) DEFAULT 0,
    "rental_price" DECIMAL(10,2) NOT NULL DEFAULT 0,
    "status" "ProductStatus" NOT NULL DEFAULT 'available',
    "retired_at" TIMESTAMP(6),
    "created_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,
    "is_featured" BOOLEAN DEFAULT false,
    "collection_id" TEXT,

    CONSTRAINT "products_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "product_images" (
    "id" TEXT NOT NULL,
    "product_id" TEXT NOT NULL,
    "url_thumb" VARCHAR(255) NOT NULL,
    "url_full" VARCHAR(255) NOT NULL,
    "is_main" BOOLEAN DEFAULT false,
    "created_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "product_images_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "product_logs" (
    "id" TEXT NOT NULL,
    "product_id" TEXT NOT NULL,
    "store_id" TEXT NOT NULL,
    "user_id" TEXT NOT NULL,
    "action" "ProductLogAction" NOT NULL,
    "cost" DECIMAL(10,2) DEFAULT 0,
    "description" TEXT,
    "created_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "product_logs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "product_transfers" (
    "id" TEXT NOT NULL,
    "product_id" TEXT NOT NULL,
    "from_store_id" TEXT NOT NULL,
    "to_store_id" TEXT NOT NULL,
    "requested_by" TEXT NOT NULL,
    "received_by" TEXT,
    "status" "TransferStatus" NOT NULL DEFAULT 'active',
    "notes" TEXT,
    "requested_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,
    "received_at" TIMESTAMP(6),
    "cancelled_by" TEXT,
    "cancelled_at" TIMESTAMP(6),

    CONSTRAINT "product_transfers_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "banners" (
    "id" TEXT NOT NULL,
    "store_id" TEXT NOT NULL,
    "title" VARCHAR(100),
    "image_url" VARCHAR(255) NOT NULL,
    "link_url" VARCHAR(255),
    "position" INTEGER DEFAULT 0,
    "is_active" BOOLEAN DEFAULT true,
    "created_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,
    "subtitle" VARCHAR(255),
    "button_text" VARCHAR(50),
    "button_variant" "BannerButtonVariant" DEFAULT 'primary',
    "overlay_position" "BannerOverlayPosition" DEFAULT 'center',
    "overlay_bg_color" VARCHAR(7),
    "text_color" VARCHAR(7) DEFAULT '#FFFFFF',
    "start_at" TIMESTAMP(6),
    "end_at" TIMESTAMP(6),
    "target_blank" BOOLEAN DEFAULT false,
    "mobile_image_url" VARCHAR(255),
    "updated_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,
    "collection_id" TEXT,

    CONSTRAINT "banners_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "rentals" (
    "id" TEXT NOT NULL,
    "store_id" TEXT NOT NULL,
    "customer_id" TEXT NOT NULL,
    "user_id" TEXT NOT NULL,
    "delivery_address_id" TEXT,
    "delivery_type" "RentalDeliveryType" DEFAULT 'pickup_store',
    "start_date" TIMESTAMP(6) NOT NULL,
    "fitting_date" TIMESTAMP(6),
    "end_date_scheduled" TIMESTAMP(6) NOT NULL,
    "end_date_real" TIMESTAMP(6),
    "laundry_days_needed" INTEGER DEFAULT 2,
    "status" "RentalStatus" NOT NULL DEFAULT 'budget',
    "total_amount" DECIMAL(10,2) NOT NULL DEFAULT 0,
    "discount" DECIMAL(10,2) DEFAULT 0,
    "penalty_fee" DECIMAL(10,2) DEFAULT 0,
    "notes" TEXT,
    "created_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "rentals_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "rental_items" (
    "id" TEXT NOT NULL,
    "rental_id" TEXT NOT NULL,
    "product_id" TEXT NOT NULL,
    "quantity" INTEGER NOT NULL DEFAULT 1,
    "unit_price" DECIMAL(10,2) NOT NULL,
    "created_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "rental_items_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "installments" (
    "id" TEXT NOT NULL,
    "rental_id" TEXT NOT NULL,
    "number" INTEGER NOT NULL,
    "total_installments" INTEGER NOT NULL,
    "value" DECIMAL(10,2) NOT NULL,
    "due_date" DATE NOT NULL,
    "amount_paid" DECIMAL(10,2) DEFAULT 0,
    "paid_at" TIMESTAMP(6),
    "status" "InstallmentStatus" NOT NULL DEFAULT 'pending',
    "type" "InstallmentType" DEFAULT 'installment',
    "notes" TEXT,
    "created_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "installments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "payments" (
    "id" TEXT NOT NULL,
    "rental_id" TEXT NOT NULL,
    "installment_id" TEXT,
    "user_id" TEXT NOT NULL,
    "amount" DECIMAL(10,2) NOT NULL,
    "type" "PaymentType" NOT NULL DEFAULT 'spontaneous',
    "payment_method" "PaymentMethod" NOT NULL,
    "paid_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,
    "cancelled_at" TIMESTAMP(6),
    "cancelled_by" TEXT,
    "cancellation_reason" TEXT,
    "notes" TEXT,
    "status" "PaymentStatus" NOT NULL DEFAULT 'confirmed',

    CONSTRAINT "payments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "receipts" (
    "id" TEXT NOT NULL,
    "payment_id" TEXT NOT NULL,
    "customer_id" TEXT NOT NULL,
    "amount" DECIMAL(10,2) NOT NULL,
    "payment_method" VARCHAR(20) NOT NULL,
    "issued_at" TIMESTAMP(6) NOT NULL,
    "created_by" TEXT,
    "whatsapp_delivery_status" "DeliveryStatus" NOT NULL DEFAULT 'pending',
    "created_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "receipts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "contracts" (
    "id" TEXT NOT NULL,
    "rental_id" TEXT NOT NULL,
    "customer_id" TEXT NOT NULL,
    "status" "ContractStatus" NOT NULL DEFAULT 'draft',
    "contract_number" VARCHAR(50),
    "lessee_signature" TEXT,
    "document_hash" VARCHAR(64) NOT NULL,
    "signed_at" TIMESTAMP(6),
    "signer_ip" VARCHAR(45),
    "device_user_agent" TEXT,
    "draft_pdf_path" VARCHAR(255),
    "signed_pdf_path" VARCHAR(255),
    "notes" TEXT,
    "issued_at" TIMESTAMP(6) NOT NULL,
    "created_by" TEXT,
    "whatsapp_delivery_status" "DeliveryStatus" NOT NULL DEFAULT 'pending',
    "email_delivery_status" "DeliveryStatus" NOT NULL DEFAULT 'pending',
    "created_at" TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "contracts_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "users_email_key" ON "users"("email");

-- CreateIndex
CREATE INDEX "idx_users_store" ON "users"("store_id");

-- CreateIndex
CREATE UNIQUE INDEX "rg_UNIQUE" ON "customers"("rg");

-- CreateIndex
CREATE UNIQUE INDEX "customers_cpf_key" ON "customers"("cpf");

-- CreateIndex
CREATE INDEX "idx_customers_store" ON "customers"("store_id");

-- CreateIndex
CREATE INDEX "idx_customers_user" ON "customers"("user_id");

-- CreateIndex
CREATE INDEX "idx_address_city" ON "addresses"("city");

-- CreateIndex
CREATE INDEX "idx_addresses_customer" ON "addresses"("customer_id");

-- CreateIndex
CREATE INDEX "idx_addresses_store" ON "addresses"("store_id");

-- CreateIndex
CREATE INDEX "idx_contacts_customer" ON "contacts"("customer_id");

-- CreateIndex
CREATE INDEX "idx_contacts_store" ON "contacts"("store_id");

-- CreateIndex
CREATE INDEX "idx_categories_parent" ON "categories"("parent_id");

-- CreateIndex
CREATE INDEX "idx_collections_active_position" ON "collections"("store_id", "is_active", "position");

-- CreateIndex
CREATE INDEX "idx_collections_store" ON "collections"("store_id");

-- CreateIndex
CREATE UNIQUE INDEX "uk_collections_store_slug" ON "collections"("store_id", "slug");

-- CreateIndex
CREATE INDEX "idx_product_status" ON "products"("status");

-- CreateIndex
CREATE INDEX "idx_products_store" ON "products"("store_id");

-- CreateIndex
CREATE INDEX "idx_products_category" ON "products"("category_id");

-- CreateIndex
CREATE INDEX "idx_featured" ON "products"("is_featured");

-- CreateIndex
CREATE INDEX "idx_products_collection" ON "products"("collection_id");

-- CreateIndex
CREATE UNIQUE INDEX "unique_code_store" ON "products"("code", "store_id");

-- CreateIndex
CREATE INDEX "idx_product_images_product" ON "product_images"("product_id");

-- CreateIndex
CREATE INDEX "idx_logs_product" ON "product_logs"("product_id");

-- CreateIndex
CREATE INDEX "idx_logs_store" ON "product_logs"("store_id");

-- CreateIndex
CREATE INDEX "idx_logs_user" ON "product_logs"("user_id");

-- CreateIndex
CREATE INDEX "idx_transfers_product" ON "product_transfers"("product_id");

-- CreateIndex
CREATE INDEX "idx_transfers_from" ON "product_transfers"("from_store_id");

-- CreateIndex
CREATE INDEX "idx_transfers_to" ON "product_transfers"("to_store_id");

-- CreateIndex
CREATE INDEX "idx_transfers_requested_by" ON "product_transfers"("requested_by");

-- CreateIndex
CREATE INDEX "idx_transfers_received_by" ON "product_transfers"("received_by");

-- CreateIndex
CREATE INDEX "idx_banners_active_position" ON "banners"("store_id", "is_active", "position");

-- CreateIndex
CREATE INDEX "idx_banners_store" ON "banners"("store_id");

-- CreateIndex
CREATE INDEX "idx_banners_collection" ON "banners"("collection_id");

-- CreateIndex
CREATE INDEX "idx_rentals_dates" ON "rentals"("start_date", "end_date_scheduled");

-- CreateIndex
CREATE INDEX "idx_rentals_store" ON "rentals"("store_id");

-- CreateIndex
CREATE INDEX "idx_rentals_customer" ON "rentals"("customer_id");

-- CreateIndex
CREATE INDEX "idx_rentals_user" ON "rentals"("user_id");

-- CreateIndex
CREATE INDEX "idx_rentals_address" ON "rentals"("delivery_address_id");

-- CreateIndex
CREATE INDEX "idx_rentals_status_id" ON "rentals"("status", "id");

-- CreateIndex
CREATE INDEX "idx_rental_items_rental" ON "rental_items"("rental_id");

-- CreateIndex
CREATE INDEX "idx_rental_items_product" ON "rental_items"("product_id");

-- CreateIndex
CREATE INDEX "idx_installments_due" ON "installments"("due_date", "status");

-- CreateIndex
CREATE INDEX "idx_installments_rental" ON "installments"("rental_id");

-- CreateIndex
CREATE INDEX "idx_installments_rental_status" ON "installments"("rental_id", "status");

-- CreateIndex
CREATE INDEX "idx_payments_rental" ON "payments"("rental_id");

-- CreateIndex
CREATE INDEX "idx_payments_installment" ON "payments"("installment_id");

-- CreateIndex
CREATE INDEX "idx_payments_user" ON "payments"("user_id");

-- CreateIndex
CREATE INDEX "idx_payments_cancelled_by" ON "payments"("cancelled_by");

-- CreateIndex
CREATE INDEX "idx_receipts_payment" ON "receipts"("payment_id");

-- CreateIndex
CREATE INDEX "idx_receipts_customer" ON "receipts"("customer_id");

-- CreateIndex
CREATE INDEX "idx_receipts_created_by" ON "receipts"("created_by");

-- CreateIndex
CREATE UNIQUE INDEX "uq_contracts_contract_number" ON "contracts"("contract_number");

-- CreateIndex
CREATE INDEX "idx_contracts_rental" ON "contracts"("rental_id");

-- CreateIndex
CREATE INDEX "idx_contracts_customer" ON "contracts"("customer_id");

-- CreateIndex
CREATE INDEX "idx_contracts_created_by" ON "contracts"("created_by");

-- AddForeignKey
ALTER TABLE "users" ADD CONSTRAINT "fk_users_store" FOREIGN KEY ("store_id") REFERENCES "stores"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "customers" ADD CONSTRAINT "fk_customers_user" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "customers" ADD CONSTRAINT "fk_customers_store" FOREIGN KEY ("store_id") REFERENCES "stores"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "addresses" ADD CONSTRAINT "fk_addresses_customer" FOREIGN KEY ("customer_id") REFERENCES "customers"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "addresses" ADD CONSTRAINT "fk_addresses_store" FOREIGN KEY ("store_id") REFERENCES "stores"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "contacts" ADD CONSTRAINT "fk_contacts_customer" FOREIGN KEY ("customer_id") REFERENCES "customers"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "contacts" ADD CONSTRAINT "fk_contacts_store" FOREIGN KEY ("store_id") REFERENCES "stores"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "categories" ADD CONSTRAINT "fk_categories_parent" FOREIGN KEY ("parent_id") REFERENCES "categories"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "collections" ADD CONSTRAINT "fk_collections_store" FOREIGN KEY ("store_id") REFERENCES "stores"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "products" ADD CONSTRAINT "fk_products_store" FOREIGN KEY ("store_id") REFERENCES "stores"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "products" ADD CONSTRAINT "fk_products_category" FOREIGN KEY ("category_id") REFERENCES "categories"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "products" ADD CONSTRAINT "fk_products_collection" FOREIGN KEY ("collection_id") REFERENCES "collections"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "product_images" ADD CONSTRAINT "fk_product_images_product" FOREIGN KEY ("product_id") REFERENCES "products"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "product_logs" ADD CONSTRAINT "fk_logs_product" FOREIGN KEY ("product_id") REFERENCES "products"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "product_logs" ADD CONSTRAINT "fk_logs_store" FOREIGN KEY ("store_id") REFERENCES "stores"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "product_logs" ADD CONSTRAINT "fk_logs_user" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "product_transfers" ADD CONSTRAINT "fk_transfers_product" FOREIGN KEY ("product_id") REFERENCES "products"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "product_transfers" ADD CONSTRAINT "fk_transfers_from" FOREIGN KEY ("from_store_id") REFERENCES "stores"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "product_transfers" ADD CONSTRAINT "fk_transfers_to" FOREIGN KEY ("to_store_id") REFERENCES "stores"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "product_transfers" ADD CONSTRAINT "fk_transfers_requested_by" FOREIGN KEY ("requested_by") REFERENCES "users"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "product_transfers" ADD CONSTRAINT "fk_transfers_received_by" FOREIGN KEY ("received_by") REFERENCES "users"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "banners" ADD CONSTRAINT "fk_banners_store" FOREIGN KEY ("store_id") REFERENCES "stores"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "banners" ADD CONSTRAINT "fk_banners_collection" FOREIGN KEY ("collection_id") REFERENCES "collections"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rentals" ADD CONSTRAINT "fk_rentals_store" FOREIGN KEY ("store_id") REFERENCES "stores"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "rentals" ADD CONSTRAINT "fk_rentals_customer" FOREIGN KEY ("customer_id") REFERENCES "customers"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "rentals" ADD CONSTRAINT "fk_rentals_user" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "rentals" ADD CONSTRAINT "fk_rentals_address" FOREIGN KEY ("delivery_address_id") REFERENCES "addresses"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "rental_items" ADD CONSTRAINT "fk_rental_items_rental" FOREIGN KEY ("rental_id") REFERENCES "rentals"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "rental_items" ADD CONSTRAINT "fk_rental_items_product" FOREIGN KEY ("product_id") REFERENCES "products"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "installments" ADD CONSTRAINT "fk_installments_rental" FOREIGN KEY ("rental_id") REFERENCES "rentals"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "payments" ADD CONSTRAINT "fk_payments_rental" FOREIGN KEY ("rental_id") REFERENCES "rentals"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "payments" ADD CONSTRAINT "fk_payments_installment" FOREIGN KEY ("installment_id") REFERENCES "installments"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "payments" ADD CONSTRAINT "fk_payments_user" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "payments" ADD CONSTRAINT "fk_payments_cancelled_by" FOREIGN KEY ("cancelled_by") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "receipts" ADD CONSTRAINT "fk_receipts_payment" FOREIGN KEY ("payment_id") REFERENCES "payments"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "receipts" ADD CONSTRAINT "fk_receipts_customer" FOREIGN KEY ("customer_id") REFERENCES "customers"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "receipts" ADD CONSTRAINT "fk_receipts_created_by" FOREIGN KEY ("created_by") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "contracts" ADD CONSTRAINT "fk_contracts_rental" FOREIGN KEY ("rental_id") REFERENCES "rentals"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "contracts" ADD CONSTRAINT "fk_contracts_customer" FOREIGN KEY ("customer_id") REFERENCES "customers"("id") ON DELETE NO ACTION ON UPDATE NO ACTION;

-- AddForeignKey
ALTER TABLE "contracts" ADD CONSTRAINT "fk_contracts_created_by" FOREIGN KEY ("created_by") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

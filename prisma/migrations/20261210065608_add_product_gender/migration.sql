-- CreateEnum
CREATE TYPE "Gender" AS ENUM ('male', 'female', 'unisex');

-- AlterTable
ALTER TABLE "products" ADD COLUMN     "gender" "Gender";

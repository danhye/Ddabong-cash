-- Drop the constraint created by Hibernate/shadow DB scripts
ALTER TABLE orders DROP CONSTRAINT IF EXISTS orders_order_status_check;

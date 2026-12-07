-- =============================================================================
-- 003_constraints.sql
-- Foreign keys, unique constraints and business-rule CHECK constraints.
--
-- Table definitions live in 002_schema.sql.
-- Indexes live in 004_indexes.sql.
-- updated_at triggers live in 005_triggers.sql.
-- =============================================================================

BEGIN;

CREATE SCHEMA IF NOT EXISTS app;


-- =============================================================================
-- CUSTOMERS
-- =============================================================================

ALTER TABLE app.customers
    ADD CONSTRAINT uq_customers_email
    UNIQUE (email);

ALTER TABLE app.customers
    ADD CONSTRAINT uq_customers_phone
    UNIQUE (phone_number);

ALTER TABLE app.customers
    ADD CONSTRAINT chk_customers_status
    CHECK (
        customer_status IN ('active', 'inactive', 'suspended', 'deleted')
    );


-- =============================================================================
-- RESTAURANTS
-- =============================================================================

ALTER TABLE app.restaurants
    ADD CONSTRAINT chk_restaurants_rating
    CHECK (
        rating IS NULL OR rating BETWEEN 0 AND 5
    );

ALTER TABLE app.restaurants
    ADD CONSTRAINT chk_restaurants_rating_count
    CHECK (
        rating_count >= 0
    );

ALTER TABLE app.restaurants
    ADD CONSTRAINT chk_restaurants_commission_rate
    CHECK (
        commission_rate BETWEEN 0 AND 1
    );

ALTER TABLE app.restaurants
    ADD CONSTRAINT chk_restaurants_min_order_amount
    CHECK (
        min_order_amount >= 0
    );

ALTER TABLE app.restaurants
    ADD CONSTRAINT chk_restaurants_coordinates
    CHECK (
        (latitude IS NULL AND longitude IS NULL)
        OR
        (
            latitude BETWEEN -90 AND 90
            AND longitude BETWEEN -180 AND 180
        )
    );


-- =============================================================================
-- MENU ITEMS
-- =============================================================================

ALTER TABLE app.menu_items
    ADD CONSTRAINT fk_menu_items_restaurant
    FOREIGN KEY (restaurant_id)
    REFERENCES app.restaurants (restaurant_id);

ALTER TABLE app.menu_items
    ADD CONSTRAINT chk_menu_items_price
    CHECK (price >= 0);

ALTER TABLE app.menu_items
    ADD CONSTRAINT chk_menu_items_quantity
    CHECK (preparation_time_minutes IS NULL OR preparation_time_minutes > 0);

ALTER TABLE app.menu_items
    ADD CONSTRAINT chk_menu_items_calories
    CHECK (calories IS NULL OR calories >= 0);


-- =============================================================================
-- RIDERS
-- =============================================================================

ALTER TABLE app.riders
    ADD CONSTRAINT uq_riders_phone
    UNIQUE (phone_number);

ALTER TABLE app.riders
    ADD CONSTRAINT uq_riders_email
    UNIQUE (email);

ALTER TABLE app.riders
    ADD CONSTRAINT chk_riders_rating
    CHECK (
        rating IS NULL OR rating BETWEEN 0 AND 5
    );

ALTER TABLE app.riders
    ADD CONSTRAINT chk_riders_status
    CHECK (
        rider_status IN (
            'active',
            'inactive',
            'suspended',
            'onboarding'
        )
    );

ALTER TABLE app.riders
    ADD CONSTRAINT chk_riders_availability
    CHECK (
        availability_status IN (
            'available',
            'busy',
            'offline'
        )
    );


-- =============================================================================
-- SERVICE CHARGE CONFIGURATION
-- =============================================================================

ALTER TABLE app.service_charge_configs
    ADD CONSTRAINT chk_service_charge_type
    CHECK (
        charge_type IN ('percentage', 'flat')
    );

ALTER TABLE app.service_charge_configs
    ADD CONSTRAINT chk_service_charge_percentage
    CHECK (
        percentage_rate IS NULL
        OR percentage_rate BETWEEN 0 AND 1
    );

ALTER TABLE app.service_charge_configs
    ADD CONSTRAINT chk_service_charge_flat_amount
    CHECK (
        flat_amount IS NULL OR flat_amount >= 0
    );

ALTER TABLE app.service_charge_configs
    ADD CONSTRAINT chk_service_charge_min_amount
    CHECK (
        min_amount IS NULL OR min_amount >= 0
    );

ALTER TABLE app.service_charge_configs
    ADD CONSTRAINT chk_service_charge_max_amount
    CHECK (
        max_amount IS NULL OR max_amount >= 0
    );

ALTER TABLE app.service_charge_configs
    ADD CONSTRAINT chk_service_charge_effective_dates
    CHECK (
        effective_to IS NULL
        OR effective_to > effective_from
    );

ALTER TABLE app.service_charge_configs
    ADD CONSTRAINT chk_service_charge_configuration
    CHECK (
        (
            charge_type = 'percentage'
            AND percentage_rate IS NOT NULL
            AND flat_amount IS NULL
        )
        OR
        (
            charge_type = 'flat'
            AND flat_amount IS NOT NULL
            AND percentage_rate IS NULL
        )
    );


-- =============================================================================
-- ORDERS
-- =============================================================================

ALTER TABLE app.orders
    ADD CONSTRAINT fk_orders_customer
    FOREIGN KEY (customer_id)
    REFERENCES app.customers (customer_id);

ALTER TABLE app.orders
    ADD CONSTRAINT fk_orders_restaurant
    FOREIGN KEY (restaurant_id)
    REFERENCES app.restaurants (restaurant_id);

ALTER TABLE app.orders
    ADD CONSTRAINT fk_orders_service_charge_config
    FOREIGN KEY (service_charge_config_id)
    REFERENCES app.service_charge_configs (service_charge_config_id);

ALTER TABLE app.orders
    ADD CONSTRAINT uq_orders_reference
    UNIQUE (order_reference);

ALTER TABLE app.orders
    ADD CONSTRAINT chk_orders_subtotal
    CHECK (subtotal >= 0);

ALTER TABLE app.orders
    ADD CONSTRAINT chk_orders_delivery_fee
    CHECK (delivery_fee >= 0);

ALTER TABLE app.orders
    ADD CONSTRAINT chk_orders_service_charge
    CHECK (service_charge >= 0);

ALTER TABLE app.orders
    ADD CONSTRAINT chk_orders_vat
    CHECK (vat_amount >= 0);

ALTER TABLE app.orders
    ADD CONSTRAINT chk_orders_discount
    CHECK (discount_amount >= 0);

ALTER TABLE app.orders
    ADD CONSTRAINT chk_orders_total_amount
    CHECK (
        total_amount =
        subtotal
        + delivery_fee
        + service_charge
        + vat_amount
        - discount_amount
    );

ALTER TABLE app.orders
    ADD CONSTRAINT chk_orders_commission
    CHECK (vendor_commission_amount >= 0);

ALTER TABLE app.orders
    ADD CONSTRAINT chk_orders_currency
    CHECK (currency = 'NGN');

ALTER TABLE app.orders
    ADD CONSTRAINT chk_orders_lifecycle
    CHECK (
        accepted_at IS NULL OR accepted_at >= ordered_at
    );

ALTER TABLE app.orders
    ADD CONSTRAINT chk_orders_ready
    CHECK (
        ready_at IS NULL
        OR accepted_at IS NULL
        OR ready_at >= accepted_at
    );

ALTER TABLE app.orders
    ADD CONSTRAINT chk_orders_completed
    CHECK (
        completed_at IS NULL
        OR ready_at IS NULL
        OR completed_at >= ready_at
    );

ALTER TABLE app.orders
    ADD CONSTRAINT chk_orders_cancelled
    CHECK (
        cancelled_at IS NULL OR cancelled_at >= ordered_at
    );

ALTER TABLE app.orders
    ADD CONSTRAINT chk_orders_coordinates
    CHECK (
        (delivery_latitude IS NULL AND delivery_longitude IS NULL)
        OR
        (
            delivery_latitude BETWEEN -90 AND 90
            AND delivery_longitude BETWEEN -180 AND 180
        )
    );


-- =============================================================================
-- ORDER ITEMS
-- =============================================================================

ALTER TABLE app.order_items
    ADD CONSTRAINT fk_order_items_order
    FOREIGN KEY (order_id)
    REFERENCES app.orders (order_id)
    ON DELETE CASCADE;

ALTER TABLE app.order_items
    ADD CONSTRAINT fk_order_items_menu_item
    FOREIGN KEY (menu_item_id)
    REFERENCES app.menu_items (menu_item_id);

ALTER TABLE app.order_items
    ADD CONSTRAINT chk_order_items_quantity
    CHECK (quantity > 0);

ALTER TABLE app.order_items
    ADD CONSTRAINT chk_order_items_unit_price
    CHECK (unit_price >= 0);

ALTER TABLE app.order_items
    ADD CONSTRAINT chk_order_items_discount
    CHECK (discount_amount >= 0);

ALTER TABLE app.order_items
    ADD CONSTRAINT chk_order_items_subtotal
    CHECK (
        subtotal = quantity * unit_price
    );


-- =============================================================================
-- PAYMENTS
-- =============================================================================

ALTER TABLE app.payments
    ADD CONSTRAINT fk_payments_order
    FOREIGN KEY (order_id)
    REFERENCES app.orders (order_id);

ALTER TABLE app.payments
    ADD CONSTRAINT uq_payment_attempt
    UNIQUE (order_id, payment_attempt_number);

ALTER TABLE app.payments
    ADD CONSTRAINT chk_payment_attempt_number
    CHECK (payment_attempt_number > 0);

ALTER TABLE app.payments
    ADD CONSTRAINT chk_payment_amount
    CHECK (amount >= 0);

ALTER TABLE app.payments
    ADD CONSTRAINT chk_refunded_amount
    CHECK (
        refunded_amount >= 0
        AND refunded_amount <= amount
    );


-- =============================================================================
-- DELIVERIES
-- =============================================================================

ALTER TABLE app.deliveries
    ADD CONSTRAINT fk_deliveries_order
    FOREIGN KEY (order_id)
    REFERENCES app.orders (order_id);

ALTER TABLE app.deliveries
    ADD CONSTRAINT fk_deliveries_rider
    FOREIGN KEY (rider_id)
    REFERENCES app.riders (rider_id);

ALTER TABLE app.deliveries
    ADD CONSTRAINT uq_delivery_order
    UNIQUE (order_id);

ALTER TABLE app.deliveries
    ADD CONSTRAINT chk_delivery_distance
    CHECK (
        distance_km IS NULL OR distance_km >= 0
    );

ALTER TABLE app.deliveries
    ADD CONSTRAINT chk_delivery_timestamps
    CHECK (
        (
            assigned_at IS NULL
            OR arrived_at_pickup_at IS NULL
            OR arrived_at_pickup_at >= assigned_at
        )
        AND
        (
            arrived_at_pickup_at IS NULL
            OR pickup_at IS NULL
            OR pickup_at >= arrived_at_pickup_at
        )
        AND
        (
            pickup_at IS NULL
            OR delivered_at IS NULL
            OR delivered_at >= pickup_at
        )
    );


-- =============================================================================
-- REVIEWS
-- =============================================================================

ALTER TABLE app.reviews
    ADD CONSTRAINT fk_reviews_order
    FOREIGN KEY (order_id)
    REFERENCES app.orders (order_id);

ALTER TABLE app.reviews
    ADD CONSTRAINT fk_reviews_customer
    FOREIGN KEY (customer_id)
    REFERENCES app.customers (customer_id);

ALTER TABLE app.reviews
    ADD CONSTRAINT fk_reviews_restaurant
    FOREIGN KEY (restaurant_id)
    REFERENCES app.restaurants (restaurant_id);

ALTER TABLE app.reviews
    ADD CONSTRAINT fk_reviews_rider
    FOREIGN KEY (rider_id)
    REFERENCES app.riders (rider_id);

ALTER TABLE app.reviews
    ADD CONSTRAINT uq_order_review_type
    UNIQUE (order_id, review_type);

ALTER TABLE app.reviews
    ADD CONSTRAINT chk_review_rating
    CHECK (
        rating BETWEEN 1 AND 5
    );

ALTER TABLE app.reviews
    ADD CONSTRAINT chk_review_target
    CHECK (
        (
            review_type = 'restaurant'
            AND restaurant_id IS NOT NULL
            AND rider_id IS NULL
        )
        OR
        (
            review_type = 'rider'
            AND rider_id IS NOT NULL
            AND restaurant_id IS NULL
        )
    );


COMMIT;
ActiveAdmin.register Order do
  permit_params :status
  actions :index, :show, :edit, :update

  index do
    id_column
    column :customer
    column :status
    column :province_name
    column :total do |order|
      number_to_currency(order.total)
    end
    column :stripe_payment_id
    column :created_at
    actions
  end

  filter :status, as: :select, collection: Order::STATUSES
  filter :created_at

  show do
    attributes_table do
      row :customer
      row :status
      row :address
      row :city
      row :postal_code
      row :province_name
      row :subtotal
      row :gst_amount
      row :pst_amount
      row :hst_amount
      row :total
      row :stripe_customer_id
      row :stripe_payment_id
      row :stripe_session_id
    end

    panel "Products in this order" do
      table_for order.order_items do
        column :product
        column :quantity
        column :unit_price
      end
    end
  end

  form do |f|
    f.semantic_errors
    f.inputs "Order Status" do
      f.input :status, as: :select, collection: Order::STATUSES, include_blank: false
    end
    f.actions
  end
end

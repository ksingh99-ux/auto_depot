class OrdersController < ApplicationController
  before_action :authenticate_customer!

  # All past orders for the logged-in customer (3.2.1)
  def index
    @orders = current_customer.orders.includes(order_items: :product).order(created_at: :desc)
  end

  def show
    @order = current_customer.orders.includes(order_items: :product).find(params[:id])
  end
end

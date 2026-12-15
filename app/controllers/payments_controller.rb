class PaymentsController < ApplicationController
  before_action :authenticate_customer!
  before_action :set_order

  # "Pay now" button for an unpaid order
  def create
    stripe_session = StripeCheckout.create_session(
      @order,
      success_url: "#{payment_success_order_url(@order)}?session_id={CHECKOUT_SESSION_ID}",
      cancel_url: payment_cancel_order_url(@order)
    )
    @order.update(stripe_session_id: stripe_session.id)
    redirect_to stripe_session.url, allow_other_host: true
  rescue Stripe::StripeError => e
    redirect_to order_path(@order), alert: "Payment error: #{e.message}"
  end

  # Stripe sends the customer back here after paying
  def success
    stripe_session = Stripe::Checkout::Session.retrieve(params[:session_id])

    if stripe_session.payment_status == "paid" && stripe_session.metadata["order_id"] == @order.id.to_s
      @order.update!(
        status: "paid",
        stripe_payment_id: stripe_session.payment_intent,
        stripe_customer_id: stripe_session.customer
      )
      redirect_to order_path(@order), notice: "Payment successful! Your order is now paid."
    else
      redirect_to order_path(@order), alert: "Payment was not completed."
    end
  rescue Stripe::StripeError => e
    redirect_to order_path(@order), alert: "Could not confirm payment: #{e.message}"
  end

  def cancel
    redirect_to order_path(@order), alert: "Payment cancelled. Your order is saved but not paid yet."
  end

  private

  def set_order
    @order = current_customer.orders.find(params[:id])
  end
end

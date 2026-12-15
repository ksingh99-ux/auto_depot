# Creates a Stripe Checkout payment page for an order (test mode)
class StripeCheckout
  def self.create_session(order, success_url:, cancel_url:)
    line_items = order.order_items.includes(:product).map do |item|
      {
        price_data: {
          currency: "cad",
          unit_amount: (item.unit_price * 100).round.to_i,
          product_data: { name: item.product.name }
        },
        quantity: item.quantity
      }
    end

    # Add each tax as its own line so Stripe's total matches our invoice
    { "GST" => order.gst_amount, "PST" => order.pst_amount, "HST" => order.hst_amount }.each do |name, amount|
      next unless amount.positive?

      line_items << {
        price_data: { currency: "cad", unit_amount: (amount * 100).round.to_i, product_data: { name: name } },
        quantity: 1
      }
    end

    Stripe::Checkout::Session.create(
      mode: "payment",
      line_items: line_items,
      customer_email: order.customer.email,
      customer_creation: "always",
      metadata: { order_id: order.id },
      success_url: success_url,
      cancel_url: cancel_url
    )
  end
end

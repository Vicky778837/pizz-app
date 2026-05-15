class OrdersController < ApplicationController
  def index
    @orders = Order.open_orders
  end

  def update
    order = Order.find(params[:id])
    order.complete!

    respond_to do |format|
      format.html { redirect_to root_path, notice: "Order marked as completed." }
      format.turbo_stream { render turbo_stream: turbo_stream.remove("order_#{order.id}") }
    end
  end
end

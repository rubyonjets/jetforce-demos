class DemoRunsController < ActionController::API
  before_action :require_demo_token, except: :health

  def health
    render json: {app: "rails-postgres", status: "ok"}
  end

  def create
    run = DemoRun.transaction do
      record = DemoRun.create!
      raise ActiveRecord::Rollback unless ProcessDemoRunJob.perform_later(record.id)
      record
    end
    return head :service_unavailable unless run

    render json: run_status(run), status: :accepted
  end

  def show
    render json: run_status(DemoRun.find(params[:id]))
  end

  private

  def require_demo_token
    response.headers["Cache-Control"] = "private, no-store"
    token = ENV["DEMO_TOKEN"]
    return if token.present? && ActiveSupport::SecurityUtils.secure_compare(request.authorization.to_s, "Bearer #{token}")

    head :unauthorized
  end

  def run_status(run)
    {id: run.id, status: run.processed_at ? "processed" : "pending", processed_at: run.processed_at}
  end
end

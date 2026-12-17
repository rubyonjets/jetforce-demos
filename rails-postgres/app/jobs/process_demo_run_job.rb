class ProcessDemoRunJob < ActiveJob::Base
  self.enqueue_after_transaction_commit = false

  def perform(run_id)
    run = DemoRun.find(run_id)
    run.with_lock do
      run.update!(processed_at: Time.current) unless run.processed_at?
    end
  end
end

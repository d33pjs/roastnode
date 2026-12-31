class InstanceBackupJob < ApplicationJob
  # Solid Queue uses another database. Its worker cannot resolve the run's
  # GlobalID until the primary database transaction has committed.
  self.enqueue_after_transaction_commit = true
  queue_as :background

  def perform(instance_backup_run)
    instance_backup_run.perform!
  end
end

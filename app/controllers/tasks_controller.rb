class TasksController < ApplicationController
  before_action :require_auth

  def index
    @tasks = current_user.scraping_tasks.order(created_at: :desc)
  end

  def show
    @task = current_user.scraping_tasks.find(params[:id])
    refresh_task_from_scraper(@task) if @task.pending? || @task.processing?
  end

  def new
    @task = current_user.scraping_tasks.new
  end

  def create
    @task = current_user.scraping_tasks.new(task_params.merge(status: :pending))

    if @task.save
      NotificationClient.new.notify(event_type: "task_created", task: @task, user: current_user)
      ScraperClient.new.enqueue(@task)
      redirect_to task_path(@task), notice: "Tarefa criada e enviada para processamento."
    else
      flash.now[:alert] = "Nao foi possivel criar a tarefa."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    task = current_user.scraping_tasks.find(params[:id])
    task.destroy
    redirect_to tasks_path, notice: "Tarefa removida."
  end

  private

  def task_params
    params.require(:scraping_task).permit(:title, :description, :url)
  end

  def refresh_task_from_scraper(task)
    data = ScraperClient.new.fetch(task)
    return if data.blank?

    task.update(
      status: data["status"],
      brand: data["brand"],
      vehicle_model: data["model"],
      price: data["price"],
      error_message: data["error_message"],
      completed_at: data["completed_at"]
    )
  end
end

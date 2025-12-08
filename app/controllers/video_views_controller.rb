class VideoViewsController < ApplicationController
  protect_from_forgery with: :exception

  # POST /videos/:video_id/views
  def create
    video = Video.find(params[:video_id])
    # viewer_token from cookie or request body
    viewer_token = params[:viewer_token].presence || cookies.signed[:viewer_token]
    unless viewer_token
      # generate one server-side too if client didn't send
      viewer_token = SecureRandom.uuid
      cookies.signed[:viewer_token] = { value: viewer_token, expires: 1.year.from_now, httponly: true }
    end

    watched_percent = params[:watched_percent].to_f
    watched_seconds = params[:watched_seconds].to_i
    view_date = Date.current

    # Basic server-side validation (enforce the 10% rule)
    min_required_percent = 10.0
    if watched_percent < min_required_percent
      render json: { error: "Not enough watch time" }, status: :unprocessable_entity
      return
    end

    # Try to create a unique view record for this video/viewer/date.
    # If it already exists (duplicate), do nothing.
    begin
      view = VideoView.create!(
        video: video,
        user: current_user,
        viewer_token: viewer_token,
        watched_seconds: watched_seconds,
        watched_percent: watched_percent,
        view_date: view_date,
        user_agent: request.user_agent,
        ip_address: request.remote_ip
      )

      # Increment cached counter on videos table
      video.increment_view_count!

      render json: { ok: true }, status: :created
    rescue ActiveRecord::RecordNotUnique
      # Already counted for this viewer today — ignore silently
      render json: { ok: false, reason: "already_counted" }, status: :ok
    rescue ActiveRecord::RecordInvalid => e
      render json: { ok: false, errors: e.record.errors.full_messages }, status: :unprocessable_entity
    end
  end
end

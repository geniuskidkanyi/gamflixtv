import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["banner"]

  connect() {
    // Show notification with slide-in effect
    console.log("Notification controller connected");
    this.bannerTargets.forEach((el) => {
      setTimeout(() => {
        el.classList.add("show-notification", "show"); // Bootstrap's "show" for fade
      }, 100)
    });
  }

  dismiss(event) {
    // Remove the notification with fade-out effect
    const banner = event.currentTarget.closest(".notification-banner");
    if (banner) {
      banner.classList.remove("show-notification", "show");
      setTimeout(() => {
        banner.remove();
      }, 500);
    }
  }
}
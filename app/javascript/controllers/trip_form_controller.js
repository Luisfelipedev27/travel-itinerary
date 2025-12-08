import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["button", "buttonText", "loading"]

  connect() {
    this.element.addEventListener("turbo:submit-end", this.reset.bind(this))
  }

  disconnect() {
    this.element.removeEventListener("turbo:submit-end", this.reset.bind(this))
  }

  submit() {
    this.buttonTextTarget.classList.add("hidden")
    this.loadingTarget.classList.remove("hidden")
    this.buttonTarget.disabled = true
  }

  reset() {
    this.buttonTextTarget.classList.remove("hidden")
    this.loadingTarget.classList.add("hidden")
    this.buttonTarget.disabled = false
  }
}

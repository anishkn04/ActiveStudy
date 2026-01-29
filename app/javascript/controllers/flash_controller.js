import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="flash"
export default class extends Controller {
  static targets = ["notification"]

  remove() {
    this.element.remove();
  }
}

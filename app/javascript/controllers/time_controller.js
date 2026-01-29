import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="time"
export default class extends Controller {
  static targets = ["time", "convertedTime"]

  connect(){
    this.convertedTimeTarget.innerText = new Date(this.timeTarget.innerText).toLocaleTimeString()
  }
}

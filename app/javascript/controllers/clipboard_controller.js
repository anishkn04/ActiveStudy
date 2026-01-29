import {Controller} from "@hotwired/stimulus"

// Connects to data-controller="clipbord"
export default class extends Controller {
    static targets = ["code", "disclaimer"]

    reset(){
        this.disclaimerTarget.innerText = "Click to copy to clipboard."
        this.disclaimerTarget.className = "absolute hidden top-20 -left-8 bg-gray-600 opacity-50 p-1 rounded text-white"
    }

    copy() {
        console.log(window.name)
        navigator.clipboard.writeText(window.location.origin + "/join/" + this.codeTarget.innerText)
        this.disclaimerTarget.innerText = "Copied!"
        this.disclaimerTarget.classList.remove("-left-8")
        this.disclaimerTarget.classList.add("left-8")
    }

    showInfo(){
        this.disclaimerTarget.classList.remove("hidden")
    }

    hideInfo(){
        this.reset()
        this.disclaimerTarget.classList.add("hidden")
    }
}

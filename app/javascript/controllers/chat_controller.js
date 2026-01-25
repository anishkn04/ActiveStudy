import {Controller} from "@hotwired/stimulus"
import consumer from "channels/consumer"

// Connects to data-controller="chat"
export default class extends Controller {
    static targets = ["messages", "input", "form"]
    static values = {topicId: Number}

    connect() {
        this.scrollToBottom()
        this.observeNewMessages()
        this.subscribeToChannel()
    }

    disconnect() {
        if (this.subscription) {
            this.subscription.unsubscribe()
        }
    }

    subscribeToChannel() {
        this.subscription = consumer.subscriptions.create(
            {channel: "TopicChannel", topic_id: this.topicIdValue},
            {
                connected() {
                    console.log("Connected to TopicChannel")
                },

                disconnected() {
                    console.log("Disconnected from TopicChannel")
                },

                received(data) {
                    console.log("Received data:", data)
                }
            }
        )
    }

    observeNewMessages() {
        const observer = new MutationObserver(() => {
            this.scrollToBottom()
        })

        observer.observe(this.messagesTarget, {childList: true})
    }

    scrollToBottom() {
        this.messagesTarget.scrollTop = this.messagesTarget.scrollHeight
    }

    submit(event) {
        if (this.inputTarget.value.trim() === "") {
            event.preventDefault()
            return
        }
    }

    clearInput() {
        this.inputTarget.value = ""
        this.inputTarget.focus()
    }

    handleKeydown(event) {
        if (event.key === "Enter" && !event.shiftKey) {
            event.preventDefault()
            this.formTarget.requestSubmit()
        }
    }
}

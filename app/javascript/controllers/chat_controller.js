import {Controller} from "@hotwired/stimulus"
import consumer from "channels/consumer"

// Connects to data-controller="chat"
export default class extends Controller {
    static targets = ["messages", "input", "form", "fileInput", "filePreview", "attachButton"]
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
        if (this.inputTarget.value.trim() === "" && this.fileInputTarget.files.length === 0) {
            event.preventDefault()
            return
        }
    }

    clearInput() {
        this.inputTarget.value = ""
        this.fileInputTarget.value = ""
        this.filePreviewTarget.innerHTML = ""
        this.attachButtonTarget.classList.remove("bg-blue-100", "border", "border-blue-500")
        this.inputTarget.focus()
    }

    handleFileChange(event) {
        const files = event.target.files
        if (files.length > 0) {
            this.attachButtonTarget.classList.add("bg-blue-100", "border", "border-blue-500")

            const fileItems = Array.from(files).map((file, index) => {
                const fileSize = this.formatFileSize(file.size)
                return `
                    <div class="flex items-center space-x-2 bg-blue-50 border border-blue-200 rounded-lg px-3 py-2">
                        <img src="/attach.svg" alt="file" class="w-4 h-4">
                        <span class="flex-1 text-sm text-gray-700 font-medium">${file.name}</span>
                        <span class="text-xs text-gray-500">${fileSize}</span>
                        <button type="button" class="text-red-500 hover:text-red-700 font-bold" data-action="click->chat#removeFile" data-file-index="${index}">×</button>
                    </div>
                `
            }).join("")

            this.filePreviewTarget.innerHTML = `
                <div class="space-y-2">
                    <div class="text-xs font-semibold text-gray-600">📎 ${files.length} file(s) attached:</div>
                    ${fileItems}
                </div>
            `
        } else {
            this.attachButtonTarget.classList.remove("bg-blue-100", "border", "border-blue-500")
            this.filePreviewTarget.innerHTML = ""
        }
    }

    formatFileSize(bytes) {
        if (bytes === 0) return '0 Bytes'
        const k = 1024
        const sizes = ['Bytes', 'KB', 'MB', 'GB']
        const i = Math.floor(Math.log(bytes) / Math.log(k))
        return Math.round((bytes / Math.pow(k, i)) * 100) / 100 + ' ' + sizes[i]
    }

    removeFile(event) {
        this.fileInputTarget.value = ""
        this.attachButtonTarget.classList.remove("bg-blue-100", "border", "border-blue-500")
        this.filePreviewTarget.innerHTML = ""
    }

    handleKeydown(event) {
        if (event.key === "Enter" && !event.shiftKey) {
            event.preventDefault()
            this.formTarget.requestSubmit()
        }
    }
}

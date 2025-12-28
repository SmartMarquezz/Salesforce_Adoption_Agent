import { LightningElement, track } from 'lwc';
import processQuery from '@salesforce/apex/CustomerSuccessAgentController.processQuery';

export default class CustomerSuccessAgent extends LightningElement {
    @track messages = [];
    @track isOpen = true; // Default to open in utility bar
    @track isLoading = false;
    @track currentQuery = '';
    @track showDashboard = false;
    @track dashboardData = null;
    isUtilityBar = false;

    connectedCallback() {
        // Check if we're in utility bar - utility bar components are always visible
        // We can detect this by checking if we're in a utility bar container
        setTimeout(() => {
            const host = this.template.host;
            const parent = host?.parentElement;
            if (parent && (parent.classList.contains('utilityBar') || 
                parent.closest('.slds-utility-bar') || 
                parent.closest('[class*="utility"]'))) {
                this.isUtilityBar = true;
                this.isOpen = true; // Always open in utility bar
                host.classList.add('utility-bar');
            }
        }, 0);
        
        // Add welcome message
        this.messages.push({
            type: 'bot',
            isUser: false,
            text: 'Hello! I\'m your Salesforce Adoption Agent. I can help you analyze team utilization and ROI. Try asking: "What is our team utilization?" or "Show me users who need training"'
        });
    }

    togglePanel() {
        // Don't allow closing if in utility bar
        if (!this.isUtilityBar) {
            this.isOpen = !this.isOpen;
        }
    }

    handleInputChange(event) {
        this.currentQuery = event.target.value;
    }

    async handleSend() {
        if (!this.currentQuery.trim()) {
            return;
        }

        // Add user message
        this.messages.push({
            type: 'user',
            isUser: true,
            text: this.currentQuery
        });

        const query = this.currentQuery;
        this.currentQuery = '';
        this.isLoading = true;

        try {
            const response = await processQuery({ query: query, limitCount: null });
            
            if (response.type === 'churnRisk' || response.type === 'utilization') {
                // Show dashboard with data
                this.dashboardData = response.data;
                this.showDashboard = true;
                
                // Add bot response message
                this.messages.push({
                    type: 'bot',
                    isUser: false,
                    text: response.message
                });
            } else {
                // Regular text response - explicitly close dashboard
                this.showDashboard = false;
                this.dashboardData = null;
                
                this.messages.push({
                    type: 'bot',
                    isUser: false,
                    text: response.message
                });
            }
        } catch (error) {
            this.messages.push({
                type: 'bot',
                isUser: false,
                text: 'Sorry, I encountered an error: ' + (error.body?.message || error.message)
            });
        } finally {
            this.isLoading = false;
        }

        // Scroll to bottom
        setTimeout(() => {
            this.scrollToBottom();
        }, 100);
    }

    handleKeyPress(event) {
        if (event.key === 'Enter' && !event.shiftKey) {
            event.preventDefault();
            this.handleSend();
        }
    }

    scrollToBottom() {
        const chatContainer = this.template.querySelector('.chat-messages');
        if (chatContainer) {
            chatContainer.scrollTop = chatContainer.scrollHeight;
        }
    }

    closeDashboard() {
        this.showDashboard = false;
        this.dashboardData = null;
    }

    get isUtilizationData() {
        return this.dashboardData && this.dashboardData.overallUtilizationScore !== undefined;
    }

    get isPanelOpen() {
        return this.isOpen;
    }

    get hasMessages() {
        return this.messages.length > 0;
    }
}
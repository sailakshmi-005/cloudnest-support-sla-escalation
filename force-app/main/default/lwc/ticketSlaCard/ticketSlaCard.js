import { LightningElement, api, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import getTicket from '@salesforce/apex/TicketController.getTicket';
import escalate from '@salesforce/apex/TicketController.escalate';

export default class TicketSlaCard extends LightningElement {
    @api recordId;
    ticket;
    error;
    isLoading = true;
    wiredResult;

    @wire(getTicket, { ticketId: '$recordId' })
    wiredTicket(result) {
        this.wiredResult = result;
        this.isLoading = false;
        if (result.data) {
            this.ticket = result.data;
            this.error = undefined;
        } else if (result.error) {
            this.error = this.reduceError(result.error);
            this.ticket = undefined;
        } else {
            this.ticket = undefined;
        }
    }

    get isEmpty() {
        return !this.isLoading && !this.error && !this.ticket;
    }

    get hoursText() {
        const h = this.ticket ? this.ticket.Hours_Remaining__c : null;
        return h === null || h === undefined ? 'Not set' : h;
    }

    get slaMessage() {
        if (this.ticket && this.ticket.Is_Overdue__c) {
            return 'SLA breached: this ticket is overdue.';
        }
        return 'Within SLA.';
    }

    get slaClass() {
        return this.ticket && this.ticket.Is_Overdue__c
            ? 'slds-text-color_error'
            : 'slds-text-color_success';
    }

    get escalateDisabled() {
        const s = this.ticket ? this.ticket.Status__c : '';
        return this.isLoading || ['Escalated', 'Resolved', 'Closed'].includes(s);
    }

    async handleEscalate() {
        this.isLoading = true;
        try {
            await escalate({ ticketId: this.recordId });
            this.dispatchEvent(new ShowToastEvent({
                title: 'Success',
                message: 'Ticket escalated.',
                variant: 'success'
            }));
            await refreshApex(this.wiredResult);
        } catch (e) {
            this.dispatchEvent(new ShowToastEvent({
                title: 'Escalation failed',
                message: this.reduceError(e),
                variant: 'error'
            }));
        } finally {
            this.isLoading = false;
        }
    }

    reduceError(error) {
        if (Array.isArray(error.body)) {
            return error.body.map((e) => e.message).join(', ');
        }
        if (error.body && error.body.message) {
            return error.body.message;
        }
        return error.message || 'Unknown error';
    }
}

import { LightningElement, api } from 'lwc';

export default class ChurnRiskDashboard extends LightningElement {
    @api dashboardData;

    get overallRiskLevel() {
        return this.dashboardData?.overallRiskLevel || 'N/A';
    }

    get overallRiskScore() {
        return this.dashboardData?.overallRiskScore || 0;
    }

    get totalCustomers() {
        return this.dashboardData?.totalCustomers || 0;
    }

    get highRiskCount() {
        return this.dashboardData?.highRiskCount || 0;
    }

    get mediumRiskCount() {
        return this.dashboardData?.mediumRiskCount || 0;
    }

    get lowRiskCount() {
        return this.dashboardData?.lowRiskCount || 0;
    }

    get customerDetails() {
        return this.dashboardData?.customerDetails || [];
    }

    get riskLevelClass() {
        const level = this.overallRiskLevel;
        if (level === 'High') {
            return 'risk-high';
        } else if (level === 'Medium') {
            return 'risk-medium';
        } else {
            return 'risk-low';
        }
    }

    get gaugePercentage() {
        return Math.min(this.overallRiskScore, 100);
    }

    get gaugeFillStyle() {
        const percentage = this.gaugePercentage;
        const color = this.gaugeColor;
        return `width: ${percentage}%; background-color: ${color};`;
    }

    get gaugeColor() {
        if (this.overallRiskScore >= 70) {
            return '#c23934'; // Red
        } else if (this.overallRiskScore >= 40) {
            return '#ffb75d'; // Orange
        } else {
            return '#04844b'; // Green
        }
    }

    get hasCustomerDetails() {
        return this.customerDetails && this.customerDetails.length > 0;
    }

    get customerDetailsWithFlags() {
        if (!this.customerDetails) return [];
        return this.customerDetails.map(customer => ({
            ...customer,
            isHighRisk: customer.riskLevel === 'High',
            isMediumRisk: customer.riskLevel === 'Medium',
            isLowRisk: customer.riskLevel === 'Low'
        }));
    }
}

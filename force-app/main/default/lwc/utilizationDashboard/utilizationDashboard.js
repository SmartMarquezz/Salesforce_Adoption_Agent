import { LightningElement, api } from 'lwc';

export default class UtilizationDashboard extends LightningElement {
    @api dashboardData;

    get overallUtilizationScore() {
        return this.dashboardData?.overallUtilizationScore || 0;
    }

    get overallUtilizationLevel() {
        return this.dashboardData?.overallUtilizationLevel || 'N/A';
    }

    get totalUsers() {
        return this.dashboardData?.totalUsers || 0;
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

    get averageROI() {
        return this.dashboardData?.averageROI || 0;
    }

    get userDetails() {
        return this.dashboardData?.userDetails || [];
    }

    get chartData() {
        if (!this.userDetails || this.userDetails.length === 0) {
            return [];
        }
        
        return this.userDetails.map((user, index) => ({
            label: user.userName || `User ${index + 1}`,
            value: user.utilizationScore || 0,
            riskLevel: user.utilizationLevel || 'Low Risk'
        }));
    }

    get riskDistributionData() {
        return [
            { label: 'High Risk', value: this.highRiskCount, color: '#c23934' },
            { label: 'Medium Risk', value: this.mediumRiskCount, color: '#ffb75d' },
            { label: 'Low Risk', value: this.lowRiskCount, color: '#04844b' }
        ];
    }

    get utilizationLevelClass() {
        const score = this.overallUtilizationScore;
        if (score >= 70) return 'utilization-high';
        if (score >= 40) return 'utilization-medium';
        return 'utilization-low';
    }

    get gaugePercentage() {
        return Math.min(this.overallUtilizationScore, 100);
    }

    get gaugeFillStyle() {
        const percentage = this.gaugePercentage;
        let color = '#04844b'; // Green
        if (percentage < 40) color = '#c23934'; // Red
        else if (percentage < 70) color = '#ffb75d'; // Orange
        
        return `background: linear-gradient(to top, ${color} ${percentage}%, #e0e5ee ${percentage}%);`;
    }

    get maxUtilizationValue() {
        if (!this.chartData || this.chartData.length === 0) return 100;
        return Math.max(...this.chartData.map(d => d.value), 100);
    }

    get barChartData() {
        return this.chartData.map(item => ({
            ...item,
            percentage: (item.value / this.maxUtilizationValue) * 100
        }));
    }

    get sortedUsers() {
        return [...this.userDetails].sort((a, b) => {
            const scoreA = a.utilizationScore || 0;
            const scoreB = b.utilizationScore || 0;
            return scoreA - scoreB; // Lowest first (needs attention)
        });
    }

    get usersWithScores() {
        return this.sortedUsers.map(user => ({
            ...user,
            engagementScore: this.formatScore(user.engagementScore),
            featureUsageScore: this.formatScore(user.featureUsageScore)
        }));
    }

    formatScore(score) {
        if (score == null || score === undefined) {
            return 0;
        }
        // Round to 1 decimal place for readability
        return Math.round(score * 10) / 10;
    }

    get barChartDataWithStyles() {
        return this.barChartData.map(item => {
            const percentage = item.percentage || 0;
            let color = '#04844b'; // Green
            if (item.riskLevel === 'High Risk') color = '#c23934';
            else if (item.riskLevel === 'Medium Risk') color = '#ffb75d';
            return {
                ...item,
                barStyle: `width: ${percentage}%; background-color: ${color};`
            };
        });
    }

    get usersWithScores() {
        return this.userDetails.map(user => ({
            ...user,
            engagementScore: this.formatScore(user.engagementScore),
            featureUsageScore: this.formatScore(user.featureUsageScore)
        }));
    }

    formatScore(score) {
        if (score == null || score === undefined || isNaN(score)) {
            return 0;
        }
        // Round to 1 decimal place for readability
        return Math.round(Number(score) * 10) / 10;
    }

    get riskDistributionDataWithStyles() {
        return this.riskDistributionData.map(risk => {
            const width = Math.min(risk.value * 10, 100);
            return {
                ...risk,
                barStyle: `background-color: ${risk.color}; width: ${width}%;`
            };
        });
    }
}


// Helix-Core NUI Script
console.log('Helix-Core NUI loaded');

// Global Helix object for NUI communication
window.Helix = window.Helix || {};

// NUI Message Handler
window.addEventListener('message', function(event) {
    const data = event.data;

    switch(data.action) {
        case 'showNotification':
            showNotification(data.message, data.type);
            break;

        case 'updateHUD':
            updateHUD(data.data);
            break;

        case 'showInventory':
            showInventory(data.items);
            break;

        case 'hideUI':
            hideUI();
            break;

        case 'showUI':
            showUI();
            break;

        default:
            console.log('Unknown NUI action:', data.action);
    }
});

// Notification system
function showNotification(message, type = 'info') {
    // Create notification element
    const notification = document.createElement('div');
    notification.className = `notification notification-${type}`;
    notification.innerHTML = `
        <div class="notification-content">
            <span class="notification-message">${message}</span>
        </div>
    `;

    // Add to container
    const container = document.getElementById('notifications') || createNotificationContainer();
    container.appendChild(notification);

    // Auto remove after 5 seconds
    setTimeout(() => {
        notification.remove();
    }, 5000);
}

function createNotificationContainer() {
    const container = document.createElement('div');
    container.id = 'notifications';
    container.className = 'notifications-container';
    document.body.appendChild(container);
    return container;
}

// HUD Update
function updateHUD(data) {
    // Update health
    if (data.health !== undefined) {
        updateProgressBar('health-bar', data.health, 200);
    }

    // Update armor
    if (data.armor !== undefined) {
        updateProgressBar('armor-bar', data.armor, 100);
    }

    // Update hunger
    if (data.hunger !== undefined) {
        updateProgressBar('hunger-bar', data.hunger, 100);
    }

    // Update thirst
    if (data.thirst !== undefined) {
        updateProgressBar('thirst-bar', data.thirst, 100);
    }

    // Update money
    if (data.money !== undefined) {
        document.getElementById('money-display').textContent = `$${data.money.toLocaleString()}`;
    }

    // Update job
    if (data.job) {
        document.getElementById('job-display').textContent = data.job;
    }
}

function updateProgressBar(elementId, value, max) {
    const element = document.getElementById(elementId);
    if (element) {
        const percentage = (value / max) * 100;
        element.style.width = `${percentage}%`;

        // Change color based on value
        if (percentage < 25) {
            element.style.backgroundColor = '#ef4444'; // Red
        } else if (percentage < 50) {
            element.style.backgroundColor = '#f59e0b'; // Yellow
        } else {
            element.style.backgroundColor = '#4ade80'; // Green
        }
    }
}

// Inventory System
function showInventory(items) {
    const inventoryContainer = document.getElementById('inventory-container');
    if (!inventoryContainer) return;

    inventoryContainer.innerHTML = '';

    items.forEach(item => {
        const itemElement = document.createElement('div');
        itemElement.className = 'inventory-item';
        itemElement.innerHTML = `
            <div class="item-icon">${item.icon || '📦'}</div>
            <div class="item-info">
                <div class="item-name">${item.label}</div>
                <div class="item-amount">x${item.amount}</div>
            </div>
        `;

        itemElement.addEventListener('click', () => {
            // Send item use event to client
            fetch(`https://${GetParentResourceName()}/useItem`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                },
                body: JSON.stringify({ item: item.name })
            });
        });

        inventoryContainer.appendChild(itemElement);
    });

    document.getElementById('inventory-modal').style.display = 'flex';
}

// UI Visibility
function hideUI() {
    document.body.style.display = 'none';
}

function showUI() {
    document.body.style.display = 'flex';
}

// Utility functions
function sendNuiMessage(action, data = {}) {
    fetch(`https://${GetParentResourceName()}/${action}`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify(data)
    });
}

// Keyboard event listeners
document.addEventListener('keydown', function(event) {
    switch(event.key) {
        case 'Escape':
            // Close any open modals
            const modals = document.querySelectorAll('.modal');
            modals.forEach(modal => {
                modal.style.display = 'none';
            });
            break;

        case 'I':
        case 'i':
            if (event.ctrlKey || event.metaKey) {
                event.preventDefault();
                sendNuiMessage('toggleInventory');
            }
            break;
    }
});

// Initialize on load
document.addEventListener('DOMContentLoaded', function() {
    console.log('Helix-Core NUI initialized');

    // Send ready signal to client
    sendNuiMessage('nuiReady');
});

// Export for global access
window.Helix.NUI = {
    showNotification,
    updateHUD,
    showInventory,
    hideUI,
    showUI,
    sendMessage: sendNuiMessage
};

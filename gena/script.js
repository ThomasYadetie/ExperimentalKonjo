// State
let participants = [];
let assignments = {};

// DOM Elements - Admin
const input = document.getElementById('participant-name');
const addBtn = document.getElementById('add-btn');
const list = document.getElementById('participant-list');
const countBadge = document.getElementById('count-badge');
const generateBtn = document.getElementById('generate-btn');
const clearBtn = document.getElementById('clear-btn');
const errorMsg = document.getElementById('error-msg');
const adminView = document.getElementById('admin-view');
const shareView = document.getElementById('share-view');
const shareLinkInput = document.getElementById('share-link-input');
const copyBtn = document.getElementById('copy-btn');
const startOverBtn = document.getElementById('start-over-btn');

// DOM Elements - Reveal
const revealView = document.getElementById('reveal-view');
const nameSelector = document.getElementById('name-selector');
const revealBtn = document.getElementById('reveal-btn');
const myResult = document.getElementById('my-result');
const resultName = document.getElementById('result-name');
const subHeading = document.getElementById('sub-heading');

// Event Listeners
addBtn.addEventListener('click', addParticipant);
input.addEventListener('keypress', (e) => {
    if (e.key === 'Enter') addParticipant();
});
clearBtn.addEventListener('click', clearAll);
generateBtn.addEventListener('click', generateAndShare);
copyBtn.addEventListener('click', copyLink);
startOverBtn.addEventListener('click', () => {
    window.location.href = window.location.pathname; // Reload cleanup
});
revealBtn.addEventListener('click', revealMatch);


// Init
checkUrlForData();

// Functions

function checkUrlForData() {
    const urlParams = new URLSearchParams(window.location.search);
    const data = urlParams.get('data');

    if (data) {
        // We are in Reveal Mode
        try {
            const decoded = atob(data);
            assignments = JSON.parse(decoded);

            // Switch views
            adminView.classList.add('hidden');
            revealView.classList.remove('hidden');
            subHeading.textContent = "Find out who you're gifting!";

            // Populate dropdown
            const names = Object.keys(assignments).sort();
            names.forEach(name => {
                const opt = document.createElement('option');
                opt.value = name;
                opt.textContent = name;
                nameSelector.appendChild(opt);
            });

        } catch (e) {
            console.error("Invalid data", e);
            alert("Invalid link!");
            window.location.href = window.location.pathname; // Clean redirect
        }
    }
}

function addParticipant() {
    const name = input.value.trim();

    if (!name) {
        showError('Please enter a name!');
        return;
    }

    if (participants.includes(name)) {
        showError('Name already exists!');
        return;
    }

    participants.push(name);
    input.value = '';
    showError(''); // Clear error
    renderList();
    updateUIState();
}

function removeParticipant(index) {
    participants.splice(index, 1);
    renderList();
    updateUIState();
}

function clearAll() {
    participants = [];
    renderList();
    updateUIState();
}

function renderList() {
    list.innerHTML = '';

    if (participants.length === 0) {
        list.innerHTML = '<li class="empty-state">No participants yet. Add some friends!</li>';
        return;
    }

    participants.forEach((name, index) => {
        const li = document.createElement('li');
        li.className = 'participant-item';
        li.innerHTML = `
            <span>${name}</span>
            <button class="delete-btn" onclick="removeParticipant(${index})">
                <i class="fas fa-trash"></i>
            </button>
        `;
        list.appendChild(li);
    });
}

function updateUIState() {
    countBadge.textContent = participants.length;
    generateBtn.disabled = participants.length < 2;
}

function showError(msg) {
    if (msg) {
        errorMsg.textContent = msg;
        errorMsg.classList.remove('hidden');
    } else {
        errorMsg.classList.add('hidden');
    }
}

function generateAndShare() {
    if (participants.length < 2) return;

    // Shuffle
    const shuffled = [...participants];
    for (let i = shuffled.length - 1; i > 0; i--) {
        const j = Math.floor(Math.random() * (i + 1));
        [shuffled[i], shuffled[j]] = [shuffled[j], shuffled[i]];
    }

    // Build Assignments Object
    const newAssignments = {};
    for (let i = 0; i < shuffled.length; i++) {
        const giver = shuffled[i];
        const receiver = shuffled[(i + 1) % shuffled.length];
        newAssignments[giver] = receiver;
    }

    // Encode
    const jsonStr = JSON.stringify(newAssignments);
    const encoded = btoa(jsonStr); // Base64 encode

    // Generate Link
    const newUrl = `${window.location.href.split('?')[0]}?data=${encoded}`;

    // Show Share View
    adminView.classList.add('hidden');
    shareView.classList.remove('hidden');
    shareLinkInput.value = newUrl;
}

function copyLink() {
    shareLinkInput.select();
    document.execCommand('copy');

    const icon = copyBtn.querySelector('i');
    icon.className = 'fas fa-check';
    setTimeout(() => icon.className = 'fas fa-copy', 2000);
}

function revealMatch() {
    const selectedName = nameSelector.value;
    if (!selectedName) return;

    const match = assignments[selectedName];
    if (match) {
        resultName.textContent = match;
        myResult.classList.remove('hidden');
        revealBtn.disabled = true; // Prevent re-clicking just for UI cleanliness
        nameSelector.disabled = true;
    }
}

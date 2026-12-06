const app = document.getElementById('app');
const calendarPanel = document.getElementById('calendarPanel');
const eventPicker = document.getElementById('eventPicker');
const adventView = document.getElementById('adventView');
const backButton = document.getElementById('backButton');
const editorToggle = document.getElementById('editorToggle');
const headerStatus = document.getElementById('headerStatus');
const doorGrid = document.getElementById('doorGrid');
const modal = document.getElementById('modal');
const toast = document.getElementById('toast');
const claimButton = document.getElementById('claimButton');

let calendarState = null;
let currentEvent = 'christmas';
let selectedDay = null;
let toastTimer = null;
let editorAllowed = false;
let eventsUnlocked = false;

const eventNames = {
    newyear: 'ÚJÉVI ESEMÉNY',
    valentine: 'VALENTIN-NAPI ESEMÉNY',
    easter: 'HÚSVÉTI ESEMÉNY',
    summer: 'NYÁRI FESZTIVÁL',
    halloween: 'HALLOWEEN EVENT',
    christmas: 'KARÁCSONYI ESEMÉNY'
};
const statusNames = {
    future: 'MÉG NEM AKTÍV',
    open: 'EVENT / AKTÍV',
    ended: 'AZ EVENT LEZÁRULT'
};
const moneyFormat = new Intl.NumberFormat('hu-HU');

function nuiPost(endpoint, data) {
    if (typeof GetParentResourceName !== 'function') return Promise.resolve();
    return fetch('https://' + GetParentResourceName() + '/' + endpoint, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify(data || {})
    }).catch(function () {});
}

function updateEditorButton() {
    editorToggle.hidden = !editorAllowed || calendarPanel.dataset.view !== 'events';
    const label = eventsUnlocked ? 'Események visszazárása' : 'Események feloldása';
    editorToggle.title = label;
    editorToggle.setAttribute('aria-label', label);
}

function updateEventCards() {
    document.querySelectorAll('.event-card[data-event]').forEach(function (card) {
        const eventId = card.dataset.event;
        const eventState = calendarState && calendarState.events ? calendarState.events[eventId] : null;
        const seasonOpen = Boolean(eventState && eventState.status === 'open');
        const ownerUnlocked = Boolean(editorAllowed && eventsUnlocked);
        const isOpen = seasonOpen || ownerUnlocked;
        const lock = card.querySelector('.event-lock');
        const state = card.querySelector('.event-card-state');

        if (!card.dataset.eventName) {
            const title = card.querySelector('strong');
            card.dataset.eventName = title ? title.textContent.trim() : eventNames[eventId] || 'Esemény';
        }

        card.disabled = !isOpen;
        card.classList.toggle('is-editor-unlocked', ownerUnlocked && !seasonOpen);
        if (lock) lock.hidden = isOpen;
        if (state) state.textContent = isOpen ? 'NYITVA' : 'ZÁRVA';
        card.setAttribute('aria-label', card.dataset.eventName + (isOpen ? ', nyitva' : ', lezárva'));
    });
}

function setEventsUnlocked(enabled) {
    eventsUnlocked = Boolean(enabled && editorAllowed);
    editorToggle.setAttribute('aria-pressed', String(eventsUnlocked));
    editorToggle.classList.toggle('is-active', eventsUnlocked);
    calendarPanel.dataset.eventsUnlocked = eventsUnlocked ? 'true' : 'false';
    updateEventCards();
    updateEditorButton();
}

function activeCalendarState() {
    return calendarState && calendarState.eventId === currentEvent ? calendarState : null;
}

function setMenuView(view) {
    const showCalendar = view === 'calendar';
    const state = activeCalendarState();
    eventPicker.hidden = showCalendar;
    adventView.hidden = !showCalendar;
    backButton.hidden = !showCalendar;
    calendarPanel.dataset.view = showCalendar ? 'advent' : 'events';
    calendarPanel.dataset.theme = showCalendar ? (state ? state.theme : currentEvent) : 'hub';
    calendarPanel.setAttribute('aria-labelledby', showCalendar ? 'mainTitle' : 'eventPickerTitle');
    headerStatus.textContent = showCalendar ?
        (state ? state.eventLabel : (eventNames[currentEvent] || 'ESEMÉNY')) : 'ESEMÉNYNAPTÁR';
    updateEditorButton();
}

function openSeason(eventId) {
    const eventState = calendarState && calendarState.events ? calendarState.events[eventId] : null;
    const ownerUnlocked = editorAllowed && eventsUnlocked;
    if (!eventNames[eventId] || (!ownerUnlocked && (!eventState || eventState.status !== 'open'))) return;

    currentEvent = eventId;
    closeModal();
    doorGrid.replaceChildren();
    setMenuView('calendar');
    nuiPost('openEvent', { event: eventId });
}

function showToast(message) {
    if (!message || !message.text) return;
    toast.textContent = message.text;
    toast.dataset.kind = message.kind || 'info';
    toast.classList.add('is-visible');
    window.clearTimeout(toastTimer);
    toastTimer = window.setTimeout(function () {
        toast.classList.remove('is-visible');
    }, 3500);
}

function rewardAmount(reward) {
    if (!reward) return '—';
    if (reward.type === 'vehicle') {
        return String(reward.model || reward.label || 'JÁRMŰ').toUpperCase();
    }
    if (reward.type === 'item') {
        return String(reward.amount) + ' × ' + String(reward.item || 'ITEM');
    }
    return '$ ' + moneyFormat.format(Number(reward.amount) || 0);
}

function rewardType(reward) {
    if (!reward) return 'NAPI JUTALOM';
    const labels = {
        cash: 'KÉSZPÉNZ',
        bank: 'BANKSZÁMLA',
        black_money: 'ZSEBPÉNZ',
        item: 'TÁRGY',
        vehicle: 'AUTÓ'
    };
    return labels[reward.type] || 'JUTALOM';
}

function openDay(day) {
    if (!day || (day.status !== 'available' && day.status !== 'claimed')) return;
    selectedDay = day;
    document.getElementById('modalDay').textContent = String(day.day).padStart(2, '0');
    document.getElementById('modalTag').textContent = (calendarState && calendarState.tag) || 'REVERSE ROLEPLAY / DAILY DROP';
    document.getElementById('rewardType').textContent = rewardType(day.reward);
    document.getElementById('rewardAmount').textContent = rewardAmount(day.reward);
    document.getElementById('rewardLabel').textContent = day.reward ? day.reward.label : 'A napi meglepetés zárva marad.';

    const title = document.getElementById('modalTitle');
    const description = document.getElementById('modalDescription');
    if (day.status === 'available') {
        title.textContent = 'A JUTALOM A TIÉD';
        description.textContent = 'Ez a napi ajtó nyitva van. Vedd át a szerver által kiosztott jutalmat.';
    } else if (day.status === 'claimed') {
        title.textContent = 'MÁR A TIÉD';
        description.textContent = 'Ezt az ajándékot már átvetted ezzel a karakterrel.';
    } else if (day.status === 'ended') {
        title.textContent = 'AZ EVENT LEZÁRULT';
        description.textContent = 'Ennek az ünnepi időszaknak vége.';
    } else {
        title.textContent = 'EZ A NAP ZÁRVA';
        description.textContent = 'Ez az ajtó még nem nyílt ki. A jutalom a megadott napon vehető át.';
    }

    claimButton.hidden = day.status !== 'available';
    claimButton.disabled = false;
    claimButton.innerHTML = 'JUTALOM ÁTVÉTELE <span>↗</span>';
    modal.classList.add('is-visible');
    modal.setAttribute('aria-hidden', 'false');
    document.getElementById('modalClose').focus();
}

function createDoor(day) {
    const state = activeCalendarState();
    const card = document.createElement('button');
    card.type = 'button';
    card.className = 'door door--' + day.status + (state && day.day === state.today ? ' door--today' : '');
    const canOpen = day.status === 'available' || day.status === 'claimed';
    card.disabled = !canOpen;

    const flag = document.createElement('span');
    flag.className = 'door-flag';
    flag.textContent = day.status === 'claimed' ? '✓ MEGVAN' :
        day.status === 'available' ? 'DROP / NYITVA' :
        day.status === 'ended' ? 'LEZÁRULT' : 'ZÁRVA';

    const number = document.createElement('span');
    number.className = 'door-number';
    number.textContent = String(day.day).padStart(2, '0');

    const caption = document.createElement('span');
    caption.className = 'door-caption';
    caption.textContent = day.reward && day.reward.label ? day.reward.label : 'NAPI MEGLEPETÉS';

    card.append(flag, number, caption);
    card.setAttribute('aria-label', 'Ünnepi ajtó ' + day.day + ', ' + flag.textContent);
    card.addEventListener('click', function () {
        openDay(day);
    });
    return card;
}

function renderState() {
    if (!calendarState) return;
    editorAllowed = calendarState.editorAllowed === true;
    if (!editorAllowed && eventsUnlocked) setEventsUnlocked(false);
    updateEventCards();
    updateEditorButton();

    if (calendarState.eventId !== currentEvent) return;
    calendarPanel.dataset.theme = calendarState.theme || currentEvent;
    headerStatus.textContent = calendarState.eventLabel || eventNames[currentEvent];
    document.getElementById('eventKicker').textContent = 'REVERSE ROLEPLAY';
    document.getElementById('eventTag').textContent = calendarState.tag || calendarState.eventLabel || '';
    document.getElementById('mainTitle').textContent = calendarState.title || currentEvent.toUpperCase();
    document.getElementById('mainTitleAccent').textContent = calendarState.accent || '';
    document.getElementById('heroSubtitle').textContent = calendarState.subtitle || '';
    document.getElementById('progressCount').textContent = String(Number(calendarState.progress) || 0).padStart(2, '0');

    const dayCount = Number(calendarState.dayCount) || 24;
    const progress = Number(calendarState.progress) || 0;
    document.getElementById('progressTotal').textContent = ' / ' + String(dayCount).padStart(2, '0');
    document.getElementById('progressFill').style.width = Math.min(100, (progress / dayCount) * 100) + '%';
    document.getElementById('eventYear').textContent = String(calendarState.year || '');
    document.getElementById('footerYear').textContent = String(calendarState.year || '');
    document.getElementById('eventDay').textContent = calendarState.today > 0 ?
        'NAP ' + String(calendarState.today).padStart(2, '0') + ' / ' + String(dayCount).padStart(2, '0') :
        (calendarState.rangeLabel || '');

    const status = document.getElementById('seasonStatus');
    status.textContent = statusNames[calendarState.season] || statusNames.future;
    status.dataset.state = calendarState.season || 'future';
    document.getElementById('footerEvent').textContent = calendarState.footer || 'SZEZONÁLIS NAPTÁR';
    document.getElementById('footerRange').textContent = calendarState.rangeLabel || '';

    doorGrid.replaceChildren();
    (calendarState.days || []).forEach(function (day) {
        doorGrid.appendChild(createDoor(day));
    });

    if (calendarState.toast) showToast(calendarState.toast);

    if (selectedDay && modal.classList.contains('is-visible')) {
        const updated = (calendarState.days || []).find(function (entry) {
            return entry.day === selectedDay.day;
        });
        if (updated) {
            selectedDay = updated;
            if (updated.status === 'claimed') {
                claimButton.hidden = true;
                document.getElementById('modalTitle').textContent = 'MÁR A TIÉD';
                document.getElementById('modalDescription').textContent = 'A jutalmat jóváírta a szerver. Köszönjük, hogy játszol!';
                document.getElementById('rewardType').textContent = rewardType(updated.reward);
                document.getElementById('rewardAmount').textContent = rewardAmount(updated.reward);
                document.getElementById('rewardLabel').textContent = updated.reward ? updated.reward.label : 'Napi jutalom';
            }
        }
    }
}

function closeModal() {
    modal.classList.remove('is-visible');
    modal.setAttribute('aria-hidden', 'true');
    selectedDay = null;
}

function closeApp() {
    closeModal();
    setEventsUnlocked(false);
    app.classList.remove('is-open');
    app.setAttribute('aria-hidden', 'true');
    nuiPost('close');
}

document.getElementById('closeButton').addEventListener('click', closeApp);
backButton.addEventListener('click', function () {
    closeModal();
    setMenuView('events');
});
editorToggle.addEventListener('click', function () {
    setEventsUnlocked(!eventsUnlocked);
    showToast({
        kind: 'info',
        text: eventsUnlocked ? 'Az események nyitva vannak.' : 'Az események újra zárolva vannak.'
    });
});

document.querySelectorAll('.event-card[data-event]').forEach(function (card) {
    card.addEventListener('click', function () {
        openSeason(card.dataset.event);
    });
});

document.getElementById('modalClose').addEventListener('click', closeModal);
document.querySelector('.modal-backdrop').addEventListener('click', closeModal);
claimButton.addEventListener('click', function () {
    if (!selectedDay || selectedDay.status !== 'available') return;
    claimButton.disabled = true;
    claimButton.textContent = 'JUTALOM KIOSZTÁSA...';
    nuiPost('claim', { event: currentEvent, day: selectedDay.day }).then(function () {
        window.setTimeout(function () {
            if (selectedDay && selectedDay.status === 'available') {
                claimButton.disabled = false;
                claimButton.innerHTML = 'JUTALOM ÁTVÉTELE <span>↗</span>';
            }
        }, 2200);
    });
});

window.addEventListener('message', function (event) {
    const message = event.data || {};
    if (message.action === 'open') {
        currentEvent = 'christmas';
        setMenuView('events');
        app.classList.add('is-open');
        app.setAttribute('aria-hidden', 'false');
    } else if (message.action === 'close') {
        setMenuView('events');
        app.classList.remove('is-open');
        app.setAttribute('aria-hidden', 'true');
        closeModal();
    } else if (message.action === 'state') {
        calendarState = message.data || null;
        updateEventCards();
        renderState();
    }
});

document.addEventListener('keydown', function (event) {
    if (event.key !== 'Escape') return;
    if (modal.classList.contains('is-visible')) {
        closeModal();
    } else if (app.classList.contains('is-open')) {
        closeApp();
    }
});
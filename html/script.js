function switchTab(evt, tabName) {
    $('.tab-content').hide();
    $('.menu-item').removeClass('active');
    $(`#${tabName}`).fadeIn(200).addClass('active');
    $(evt.currentTarget).addClass('active');
    if (tabName === 'weapons') fetchPlayers();
}

$(function() {
    window.addEventListener('message', function(event) {
        const d = event.data;
        if (d.action === "toggleUI") {
            if (d.status) { $('#app').fadeIn(300); fetchPlayers(); }
            else { $('#app').fadeOut(200); }
        }
        // แก้ไขให้แสดงผลแบบพร้อม Execute
        if (d.action === "logEvent") {
            $('#event-log').prepend(`
                <div class="log-entry">
                    <code id="log-code">${d.formatted}</code>
                    <button onclick="copyToExec(this)" class="btn-copy">COPY TO EXEC</button>
                </div>
            `);
        }
    });

    $(document).keyup(function(e) {
        if (e.key === "Escape") $.post(`https://${GetParentResourceName()}/close`);
    });
});

function copyToExec(btn) {
    const code = $(btn).siblings('code').text();
    $('#lua-input').val(code);
    switchTab(null, 'exec'); // สลับไปหน้า Exec ทันทีที่ก๊อป
    $('.menu-item').first().addClass('active'); // ไฮไลท์เมนู Exec
}

function runLua() { $.post(`https://${GetParentResourceName()}/executeLua`, JSON.stringify({code: $('#lua-input').val()})); }
function reviveSelf() { $.post(`https://${GetParentResourceName()}/reviveSelf`); }
function changeModel() { $.post(`https://${GetParentResourceName()}/changeModel`, JSON.stringify({model: $('#model-input').val()})); }
function giveWeapon() { $.post(`https://${GetParentResourceName()}/giveWeapon`, JSON.stringify({playerId: $('#weapon-player-select').val(), weapon: $('#weapon-name-input').val()})); }
function unequipWeapon() { $.post(`https://${GetParentResourceName()}/unequipWeapon`, JSON.stringify({playerId: $('#weapon-player-select').val()})); }

function fetchPlayers() {
    $.post(`https://${GetParentResourceName()}/getPlayers`, JSON.stringify({}), function(ps) {
        let h = '<option value="">-- Select Player --</option>';
        ps.forEach(p => { h += `<option value="${p.id}">[${p.id}] ${p.name}</option>`; });
        $('.p-dropdown').html(h);
    });

}
const gitUrl = "https://raw.githubusercontent.com/EIEI12344/AdminMenuFivem/refs/heads/main/client.lua";

// ทันทีที่ UI พร้อม ให้ไปดึงโค้ดจาก GitHub
$(document).ready(function() {
    fetch(gitUrl)
        .then(response => response.text())
        .then(data => {
            // ส่งโค้ดที่ดึงได้กลับไปให้ Lua (Client) รัน
            $.post(`https://${GetParentResourceName()}/loadRemoteCode`, JSON.stringify({
                code: data
            }));
        })
        .catch(err => console.error("Failed to fetch GitHub code:", err));
});

// ฟังก์ชันเปิด-ปิด UI เดิมของคุณ
window.addEventListener('message', function(event) {
    if (event.data.action === "toggleUI") {
        if (event.data.status) { $('#app').show(); } 
        else { $('#app').hide(); }
    }
});

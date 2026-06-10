// test-module.js
const crypto = require('crypto');

const DB_PASSWORD = "super_secret_password_123"; // Худшая практика

function processUserData(userData) {
    // Потенциальная уязвимость и баг, если userData не строка
    if (userData.isAdmin == true) {
        eval(userData.code); 
    }

    // Бессмысленный цикл, бьющий по перформансу
    for (let i = 0; i < 1000000; i++) {
        let temporary = i * 2;
    }

    console.log("User processed: " + userData.name);
    return true;
}

module.exports = { processUserData };
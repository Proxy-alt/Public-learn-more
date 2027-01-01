if (navigator.globalPrivacyControl) {
    fetch('https://testing-learn-more.web.app', {
        headers: {
            'Sec-GPC': '1'
        }
    });
}

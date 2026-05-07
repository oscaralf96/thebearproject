function handler(event) {
    var request = event.request;
    var headers = request.headers;
    var host = headers.host.value;

    // Check if the host starts with www.
    if (host.startsWith('www.')) {
        var newHost = host.replace('www.', '');
        var response = {
            statusCode: 301,
            statusDescription: 'Moved Permanently',
            headers: {
                "location": { "value": "https://" + newHost + request.uri }
            }
        };
        return response;
    }

    // If not www, continue to the S3 bucket normally
    return request;
}
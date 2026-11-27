const http = require('http');

const PORT = process.env.PORT || 3000;

console.log("Hello world!");

const server = http.createServer((req, res) => {
    res.end('Hello world! This is node on docker :D');
});

server.listen(PORT, () => {
    console.log(`Server running on port ${PORT}`);
});

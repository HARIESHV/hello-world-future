// Vercel serverless equivalent of the Express GET /api/hello endpoint.
module.exports = function handler(_req, res) {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Cache-Control', 'no-store');
  res.status(200).json({ message: 'Hello World!' });
};

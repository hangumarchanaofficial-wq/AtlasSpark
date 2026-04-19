require('dotenv').config();

const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');

require('./config/db');

const app = express();
const PORT = process.env.PORT || 5000;

app.use(helmet());
app.use(cors({ origin: process.env.CLIENT_URL || 'http://localhost:3000' }));
app.use(express.json());
app.use(morgan('dev'));

app.get('/health', (req, res) => {
  res.status(200).json({
    status: 'ok',
    service: 'atlasspark-server',
    timestamp: new Date().toISOString(),
  });
});

// app.use('/api/auth', require('./domains/auth/auth.routes'));
// app.use('/api/business', require('./domains/business/business.routes'));

app.use((err, req, res, next) => {
  console.error('Unhandled error:', err);
  res.status(err.status || 500).json({
    error: err.message || 'Internal server error',
    success: false,
  });
});

app.listen(PORT, () => {
  console.log(`AtlasSpark server running on port ${PORT}`);
});

module.exports = app;

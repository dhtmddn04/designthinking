/** CCTV 프로그램이 전송한 정류장별 최신 대기인원을 제공한다. */
const express = require('express');

const router = express.Router();

const allowedStations = ['정문', '외대', '전정대'];

// 집계는 메모리에 유지한다. 정류장별 최초 수신 전 값은 0명, 갱신 시각은 null이다.
const waitingCounts = {
  정문: {
    count: 0,
    updatedAt: null,
  },
  외대: {
    count: 0,
    updatedAt: null,
  },
  전정대: {
    count: 0,
    updatedAt: null,
  },
};

// Python CCTV 프로그램이 현재 인원 수를 보내는 API
router.post('/', (req, res) => {
  const { station, count } = req.body;

  if (!allowedStations.includes(station)) {
    return res.status(400).json({
      success: false,
      message: '지원하지 않는 정류장입니다.',
    });
  }

  const numericCount = Number(count);

  if (!Number.isInteger(numericCount) || numericCount < 0) {
    return res.status(400).json({
      success: false,
      message: '대기인원 값이 올바르지 않습니다.',
    });
  }

  waitingCounts[station] = {
    count: numericCount,
    updatedAt: new Date().toISOString(),
  };

  console.log(`[CCTV] ${station} 현재 대기인원: ${numericCount}명`);

  return res.json({
    success: true,
    station,
    count: numericCount,
    updatedAt: waitingCounts[station].updatedAt,
  });
});

// Flutter 앱이 현재 대기인원을 조회하는 API
router.get('/', (req, res) => {
  const station = req.query.station?.trim();

  if (!allowedStations.includes(station)) {
    return res.status(400).json({
      success: false,
      message: '지원하지 않는 정류장입니다.',
    });
  }

  return res.json({
    success: true,
    station,
    count: waitingCounts[station].count,
    updatedAt: waitingCounts[station].updatedAt,
  });
});

module.exports = router;
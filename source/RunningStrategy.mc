using Toybox.Lang;
using ILensProtocol;

//! Running mode metric strategy.
//! 기존 RunVisionIQView.compute() 의 패킷 생성 로직을 그대로 이전.
//! 변경 시 testRunningStrategy_* 테스트가 회귀를 잡아낸다.
class RunningStrategy extends MetricStrategy {

    function initialize() {
        MetricStrategy.initialize();
    }

    //! 러닝 한 바퀴(전체 메트릭) 갱신 목표 주기(초). 페이싱 도입 후 전송 자체엔 직접 안 쓰이나
    //! (주기는 buildTickPackets 의 1개/tick 회전에 내재화됨) 의도 문서화용으로 유지.
    function getTransmitIntervalSeconds() as Lang.Number {
        return 5;
    }

    //! 메트릭 패킷을 순서대로 생성. valid 플래그가 false 인 메트릭은 패킷을 만들지 않는다.
    //! → iLens 가 stale 0 으로 갱신되지 않고 직전 유효값 유지.
    //! Sport Time 은 garmin timer 가 항상 정확하므로 무조건 전송.
    function buildPackets(values as MetricValues) as Lang.Array<Lang.ByteArray> {
        var packets = [] as Lang.Array<Lang.ByteArray>;
        packets.add(ILensProtocol.createExerciseTimePacket(values.elapsedSeconds));
        if (values.speedValid) {
            // 글래스 표시 역산(러닝 전용) — 글래스가 값÷60 소수2자리 표시 → "분.초"로 보이게
            packets.add(ILensProtocol.createVelocityPacket(ILensProtocol.encodePaceForGlass(values.paceSeconds)));
        }
        if (values.hrValid) {
            packets.add(ILensProtocol.createHeartRatePacket(values.hr));
        }
        if (values.cadenceValid) {
            packets.add(ILensProtocol.createCadencePacket(values.cadence));
        }
        if (values.distanceValid) {
            packets.add(ILensProtocol.createDistancePacket(values.distance));
        }
        return packets;
    }
}

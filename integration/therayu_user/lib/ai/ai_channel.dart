/// ============================================================================
/// AI DATA CHANNELS — the contract between the doctor and patient apps
/// ============================================================================
/// The doctor app opens two WebRTC data channels on the call's peer connection
/// before it creates the offer:
///
///   "ai"      unordered, no retransmits. Carries one pose result per frame,
///             patient -> doctor, exactly as the AI server sent it. A lost or
///             late result is simply replaced by the next one, so a dropped
///             packet never holds the skeleton back.
///
///   "ai-ctl"  reliable and ordered. Small JSON control messages both ways:
///
///     doctor -> patient
///       {"t":"ai_start","mode":"UPPER_BODY"}   start sending frames to the AI
///       {"t":"ai_stop"}                         stop
///       {"t":"server","msg":{...}}              forwarded to the AI server
///                                               (set_mode, set_hands,
///                                               set_complexity, set_filter,
///                                               reset_rom)
///       {"t":"guide","on":true,"alert":"beep"}  voice guide settings; alert is
///                                               "beep" (default) or "siren"
///       {"t":"guide_now"}                       say the current positioning
///                                               instruction straight away
///
///     patient -> doctor
///       {"t":"ai_status","state":"<AiState.name>","detail":"..."}
///       {"t":"server","msg":{...}}              AI server acks / errors
///
/// The video and audio of the call never depend on these channels: if either
/// is missing or closed, the call carries on without the AI.
/// ============================================================================
class AiChannel {
  const AiChannel._();

  static const String poseLabel = 'ai';
  static const String controlLabel = 'ai-ctl';

  /// AI server control messages the patient app is willing to forward.
  static const Set<String> forwardable = <String>{
    'set_mode',
    'set_hands',
    'set_complexity',
    'set_filter',
    'reset_rom',
  };
}

/// Where the patient's AI stream is, as shown on both screens.
enum AiState {
  off,
  connecting,
  running,
  reconnecting,
  failed;

  static AiState fromName(String? name) =>
      AiState.values.firstWhere((s) => s.name == name, orElse: () => AiState.off);
}

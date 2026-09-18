// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_log.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class EventLogAdapter extends TypeAdapter<EventLog> {
  @override
  final int typeId = 1;

  @override
  EventLog read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EventLog(
      eventName: fields[0] as String,
      timestamp: fields[1] as DateTime,
      osVersion: fields[2] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, EventLog obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.eventName)
      ..writeByte(1)
      ..write(obj.timestamp)
      ..writeByte(2)
      ..write(obj.osVersion);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EventLogAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

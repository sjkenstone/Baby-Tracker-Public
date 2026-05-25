// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feed_record.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FeedRecordAdapter extends TypeAdapter<FeedRecord> {
  @override
  final int typeId = 0;

  @override
  FeedRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FeedRecord(
      id: fields[0] as String,
      startTime: fields[1] as DateTime,
      endTime: fields[2] as DateTime,
      duration: fields[3] as Duration,
    );
  }

  @override
  void write(BinaryWriter writer, FeedRecord obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.startTime)
      ..writeByte(2)
      ..write(obj.endTime)
      ..writeByte(3)
      ..write(obj.duration);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FeedRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

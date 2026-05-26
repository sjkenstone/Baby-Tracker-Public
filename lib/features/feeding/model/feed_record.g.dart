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
      feedSide: fields.containsKey(4) ? fields[4] as FeedSide : FeedSide.left,
      feedingType: fields.containsKey(5) ? fields[5] as String? : null,
      notes: fields.containsKey(6) ? fields[6] as String? : null,
    );
  }

  @override
  void write(BinaryWriter writer, FeedRecord obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.startTime)
      ..writeByte(2)
      ..write(obj.endTime)
      ..writeByte(3)
      ..write(obj.duration)
      ..writeByte(4)
      ..write(obj.feedSide)
      ..writeByte(5)
      ..write(obj.feedingType)
      ..writeByte(6)
      ..write(obj.notes);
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

class FeedSideAdapter extends TypeAdapter<FeedSide> {
  @override
  final int typeId = 1;

  @override
  FeedSide read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return FeedSide.left;
      case 1:
        return FeedSide.right;
      case 2:
        return FeedSide.both;
      default:
        return FeedSide.left;
    }
  }

  @override
  void write(BinaryWriter writer, FeedSide obj) {
    switch (obj) {
      case FeedSide.left:
        writer.writeByte(0);
        break;
      case FeedSide.right:
        writer.writeByte(1);
        break;
      case FeedSide.both:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FeedSideAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

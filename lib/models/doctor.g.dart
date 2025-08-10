// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'doctor.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DoctorAdapter extends TypeAdapter<Doctor> {
  @override
  final int typeId = 2;

  @override
  Doctor read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Doctor(
      name: fields[0] as String,
      image: fields[1] as String,
      yearExp: fields[2] as int,
      clinicName: fields[3] as String,
      clinicLocation: fields[4] as String,
      days: (fields[5] as List).cast<String>(),
      timings: fields[6] as String,
      specialization: fields[7] as String,
      clinicCharge: fields[8] as double,
      mobile: fields[9] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Doctor obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.image)
      ..writeByte(2)
      ..write(obj.yearExp)
      ..writeByte(3)
      ..write(obj.clinicName)
      ..writeByte(4)
      ..write(obj.clinicLocation)
      ..writeByte(5)
      ..write(obj.days)
      ..writeByte(6)
      ..write(obj.timings)
      ..writeByte(7)
      ..write(obj.specialization)
      ..writeByte(8)
      ..write(obj.clinicCharge)
      ..writeByte(9)
      ..write(obj.mobile);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DoctorAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

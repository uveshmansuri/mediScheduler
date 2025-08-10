// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserModelAdapter extends TypeAdapter<UserModel> {
  @override
  final int typeId = 0;

  @override
  UserModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserModel(
      email: fields[0] as String,
      name: fields[1] as String,
      mobile: fields[2] as String,
    );
  }

  @override
  void write(BinaryWriter writer, UserModel obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.email)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.mobile);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class AppointmentBookingAdapter extends TypeAdapter<AppointmentBooking> {
  @override
  final int typeId = 1;

  @override
  AppointmentBooking read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AppointmentBooking(
      patientName: fields[0] as String,
      patientGender: fields[1] as String,
      patientAge: fields[2] as String,
      doctor: fields[3] as Doctor,
      bookingDate: fields[4] as String,
      paid: fields[5] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, AppointmentBooking obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.patientName)
      ..writeByte(1)
      ..write(obj.patientGender)
      ..writeByte(2)
      ..write(obj.patientAge)
      ..writeByte(3)
      ..write(obj.doctor)
      ..writeByte(4)
      ..write(obj.bookingDate)
      ..writeByte(5)
      ..write(obj.paid);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppointmentBookingAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

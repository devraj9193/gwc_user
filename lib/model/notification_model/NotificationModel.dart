import 'package:flutter/material.dart';

class NotificationModel {
	int? status;
	int? errorCode;
	String? key;
	List<ChildNotificationModel>? data;

	NotificationModel({this.status, this.errorCode, this.key, this.data});

	NotificationModel.fromJson(Map<String, dynamic> json) {
		status = json['status'];
		errorCode = json['errorCode'];
		key = json['key'].toString();
		if (json['data'] != null) {
			data = <ChildNotificationModel>[];
			json['data'].forEach((v) {
				data!.add(ChildNotificationModel.fromJson(v));
			});
		}
	}

	Map<String, dynamic> toJson() {
		final Map<String, dynamic> data = <String, dynamic>{};
		data['status'] = status;
		data['errorCode'] = errorCode;
		data['key'] = key;
		if (this.data != null) {
			data['data'] = this.data!.map((v) => v.toJson()).toList();
		}
		return data;
	}
}

class ChildNotificationModel {
	int? id;
	int? userId;
	int? doctorId;
	String? type;
	String? subject;
	String? userMsg;
	String? doctorMsg;
	String? successMsg;
	String? managerMsg;
	String? isUser;
	String? isDoctor;
	String? isSuccess;
	String? isManager;
	String? message;
	String? internalMessage;
	String? requestId;
	String? notificationType;
	String? isReadUser;
	String? isReadDoctor;
	String? isReadSuccess;
	String? isReadManager;
	String? addedBy;
	String? successMember;
	String? createdAt;
	String? updatedAt;

	Color? color;
	IconData? icon;
	String? tag;

	ChildNotificationModel(
			{this.id,
				this.userId,
				this.doctorId,
				this.type,
				this.subject,
				this.userMsg,
				this.doctorMsg,
				this.successMsg,
				this.managerMsg,
				this.isUser,
				this.isDoctor,
				this.isSuccess,
				this.isManager,
				this.message,
				this.internalMessage,
				this.requestId,
				this.notificationType,
				this.isReadUser,
				this.isReadDoctor,
				this.isReadSuccess,
				this.isReadManager,
				this.addedBy,
				this.successMember,
				this.createdAt,
				this.updatedAt});

	ChildNotificationModel.fromJson(Map<String, dynamic> json) {
		id = json['id'];
		userId = json['user_id'];
		doctorId = json['doctor_id'];
		type = json['type'].toString();
		subject = json['subject'].toString();
		userMsg = json['user_msg'].toString();
		doctorMsg = json['doctor_msg'].toString();
		successMsg = json['success_msg'].toString();
		managerMsg = json['manager_msg'].toString();
		isUser = json['is_user'].toString();
		isDoctor = json['is_doctor'].toString();
		isSuccess = json['is_success'].toString();
		isManager = json['is_manager'].toString();
		message = json['message'].toString();
		internalMessage = json['internal_message'].toString();
		requestId = json['request_id'].toString();
		notificationType = json['notification_type'].toString();
		isReadUser = json['is_read_user'].toString();
		isReadDoctor = json['is_read_doctor'].toString();
		isReadSuccess = json['is_read_success'].toString();
		isReadManager = json['is_read_manager'].toString();
		addedBy = json['added_by'].toString();
		successMember = json['success_member'].toString();
		createdAt = json['created_at'].toString();
		updatedAt = json['updated_at'].toString();
	}

	Map<String, dynamic> toJson() {
		final Map<String, dynamic> data = <String, dynamic>{};
		data['id'] = id;
		data['user_id'] = userId;
		data['doctor_id'] = doctorId;
		data['type'] = type;
		data['subject'] = subject;
		data['user_msg'] = userMsg;
		data['doctor_msg'] = doctorMsg;
		data['success_msg'] = successMsg;
		data['manager_msg'] = managerMsg;
		data['is_user'] = isUser;
		data['is_doctor'] = isDoctor;
		data['is_success'] = isSuccess;
		data['is_manager'] = isManager;
		data['message'] = message;
		data['internal_message'] = internalMessage;
		data['request_id'] = requestId;
		data['notification_type'] = notificationType;
		data['is_read_user'] = isReadUser;
		data['is_read_doctor'] = isReadDoctor;
		data['is_read_success'] = isReadSuccess;
		data['is_read_manager'] = isReadManager;
		data['added_by'] = addedBy;
		data['success_member'] = successMember;
		data['created_at'] = createdAt;
		data['updated_at'] = updatedAt;
		return data;
	}
}
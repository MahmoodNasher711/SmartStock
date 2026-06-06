import 'dart:io';
import 'package:flutter/material.dart';

final TextEditingController nameController = TextEditingController();
final TextEditingController companyController = TextEditingController();

bool isUpdate = false;
//التحقق من صحة المدخلات
GlobalKey<FormState> globalKey = GlobalKey<FormState>();
GlobalKey<FormState> formkeyp = GlobalKey<FormState>();

///////////for product
final TextEditingController nameProController = TextEditingController();
final TextEditingController typeController = TextEditingController();
final TextEditingController numberOfProductsController = TextEditingController();
final TextEditingController startDateController = TextEditingController();
final TextEditingController endDateController = TextEditingController();
final TextEditingController barcodeController = TextEditingController();

File? selectedImage;
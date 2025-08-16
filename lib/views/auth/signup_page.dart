import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:social_media_app/utils/colors.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../models/user_model.dart';
import '../../utils/validators.dart';
import 'login_page.dart';
import 'package:geolocator/geolocator.dart'; 
import 'package:geocoding/geocoding.dart'; 
import '../../widgets/phone_auth_widget.dart';



class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final fullNameController = TextEditingController();
  final phoneController = TextEditingController();
  final pinCodeController = TextEditingController();
  final qualificationController = TextEditingController();
  final occupationController = TextEditingController();
  final interestController = TextEditingController();
  final referralController = TextEditingController();
  final otherEducationController = TextEditingController();
  final locationController = TextEditingController(); 

  XFile? pickedImage;
  DateTime? selectedDOB;
  String? selectedGender;
  String? selectedEducation;
  String? selectedLocation; 
  String? country;
  String? state;
  String? city;

  final List<String> educationOptions = ['10th', 'Plus Two', 'Diploma', 'Bachelors', 'Masters', 'Other'];
  final List<String> interestOptions = ['Sports', 'Music', 'Reading', 'Travel', 'Cooking', 'Photography'];
  final List<String> selectedInterests = [];

  bool termsAccepted = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    fullNameController.dispose();
    phoneController.dispose();
    pinCodeController.dispose();
    qualificationController.dispose();
    occupationController.dispose();
    interestController.dispose();
    referralController.dispose();
    otherEducationController.dispose();
    locationController.dispose();
    super.dispose();
  }

  Future<void> pickImage() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        pickedImage = image;
      });
    }
  }

  Future<void> pickDOB() async {

    final DateTime maxDate = DateTime.now().subtract(const Duration(days: 365 * 16));

    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDOB ?? maxDate, 
      firstDate: DateTime(1900), 
      lastDate: maxDate, 
    );
    if (picked != null) {
      setState(() => selectedDOB = picked);
    }
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
 
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location services are disabled. Please enable them.')),
        );
      }
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location permissions are denied.')),
          );
        }
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'Location permissions are permanently denied, we cannot request permissions.')),
        );
      }
      return;
    }

   
    try {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        setState(() {
          selectedLocation =
              "${place.locality}, ${place.administrativeArea}, ${place.country}";
          locationController.text = selectedLocation!;
          country = place.country;
          state = place.administrativeArea;
          city = place.locality;
          pinCodeController.text = place.postalCode ?? '';
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching location: $e')),
        );
      }
    }
  }

  void addInterest(String interest) {
    if (interest.isNotEmpty && !selectedInterests.contains(interest)) {
      setState(() {
        selectedInterests.add(interest);
        interestController.text = selectedInterests.join(', ');
      });
    }
  }

  void removeInterest(String interest) {
    setState(() {
      selectedInterests.remove(interest);
      interestController.text = selectedInterests.join(', ');
    });
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = Provider.of<AuthViewModel>(context);

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: authViewModel.isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 20.0),
                        color: Colors.white,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 20),
                            const Text(
                              "Create Account",
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppColors.progressBackground,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      GestureDetector(
                        onTap: pickImage,
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            CircleAvatar(
                              radius: 50,
                              backgroundImage: pickedImage != null
                                  ? FileImage(File(pickedImage!.path))
                                  : null,
                              backgroundColor: AppColors.progressBackground.withOpacity(0.2),
                              child: pickedImage == null
                                  ? const Icon(Icons.person, size: 50, color: AppColors.textSecondary)
                                  : null,
                            ),
                            Positioned(
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: AppColors.grey,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 2),
                                ),
                                child: const Icon(Icons.edit, size: 20, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              spreadRadius: 1,
                              blurRadius: 5,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            field("Full Name", fullNameController, validator: Validators.validateName),
                            field("Email", emailController, validator: Validators.validateEmail),
                            field("Password", passwordController, obscure: true, validator: Validators.validatePassword),
                            field("Confirm Password", confirmPasswordController, obscure: true,
                                validator: (val) => Validators.validateConfirmPassword(val, passwordController.text)),
                           
                           
PhoneAuthWidget(
  phoneController: phoneController,
  onVerified: (phone) {
    
    debugPrint("Phone verified: $phone");
   
  },
  onCodeSent: (verificationId) {

    debugPrint("Verification ID: $verificationId");
  },
),
                            dobField(),
                            genderRadioButtons(),
                          ],
                        ),
                      ),

                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              spreadRadius: 1,
                              blurRadius: 5,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            locationField(),
                            field("Pin Code", pinCodeController, validator: Validators.validatePinCode),
                          ],
                        ),
                      ),

                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              spreadRadius: 1,
                              blurRadius: 5,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            educationDropdown(),
                            if (selectedEducation == 'Other')
                              field("Specify Education", otherEducationController),
                            field("Occupation", occupationController),
                            interestChips(),
                            field("Referral Code (Optional)", referralController, isOptional: true),
                            termsCheckbox(),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: ElevatedButton(
                          onPressed: () async {
                           
                            if (!_formKey.currentState!.validate()) {
                              
                              setState(() {});
                              return;
                            }

                          
                            if (selectedDOB == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Please select your Date of Birth")),
                              );
                              return;
                            }

                           
                            if (selectedGender == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Please select your Gender")),
                              );
                              return;
                            }

                           
                            if (selectedLocation == null || selectedLocation!.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Please select your Location")),
                              );
                              return;
                            }

                           
                            if (!termsAccepted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Please accept terms and conditions")),
                              );
                              return;
                            }

                            final user = await authViewModel.registerWithEmail(
                              emailController.text.trim(),
                              passwordController.text,
                            );

                            if (user != null) {
                              String? imageUrl;
                              if (pickedImage != null) {
                                imageUrl = await authViewModel.uploadProfilePic(user.uid, pickedImage!);
                              }

                              final userModel = UserModel(
                                uid: user.uid,
                                fullName: fullNameController.text,
                                email: emailController.text,
                                phone: phoneController.text,
                                dob: selectedDOB?.toIso8601String() ?? "",
                                gender: selectedGender ?? "",
                                country: country ?? "", 
                                state: state ?? "",     
                                city: city ?? "",       
                                location: selectedLocation ?? "",
                                pinCode: pinCodeController.text,
                                qualification: selectedEducation == 'Other'
                                    ? otherEducationController.text
                                    : selectedEducation ?? "",
                                occupation: occupationController.text,
                                interests: selectedInterests.join(', '), 
                                referralCode: referralController.text,
                                profileUrl: imageUrl,
                              );

                              await authViewModel.saveUserProfile(userModel);
                              if (mounted) {
                                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage()));
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Signup successful")));
                              }
                            } else {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Signup failed")));
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.blue,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            minimumSize: const Size(double.infinity, 50),
                          ),
                          child: const Text("Continue", style: TextStyle(color: Colors.white, fontSize: 18)),
                        ),
                      ),

                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Already have an account? ", style: TextStyle(color: AppColors.textPrimary)),
                          GestureDetector(
                            onTap: () => Navigator.pushReplacement(
                                context, MaterialPageRoute(builder: (_) => const LoginPage())),
                            child: const Text("Login",
                                style: TextStyle(
                                    color: AppColors.blue, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget field(String hint, TextEditingController controller, {bool obscure = false, String? Function(String?)? validator, bool isOptional = false, bool isMobile = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        validator: isOptional ? null : validator ?? (val) => val == null || val.isEmpty ? 'Required' : null,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: AppColors.textSecondary),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.blue),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: AppColors.textSecondary.withOpacity(0.4)),
            borderRadius: BorderRadius.circular(8),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.red),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.red, width: 2.0),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          suffixIcon: isMobile
              ? Padding(
                  padding: const EdgeInsets.only(right: 12.0),
                  child: TextButton(
                    onPressed: () {
                     
                    },
                    child: const Text(
                      "Send OTP",
                      style: TextStyle(color: AppColors.blue, fontWeight: FontWeight.bold),
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }

  Widget dobField() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: GestureDetector(
        onTap: pickDOB,
        child: AbsorbPointer(
          child: TextFormField(
            controller: TextEditingController(
              text: selectedDOB == null
                  ? ""
                  : "${selectedDOB!.day}/${selectedDOB!.month}/${selectedDOB!.year}",
            ),
            validator: (val) => selectedDOB == null ? 'Required' : null,
            decoration: InputDecoration(
              hintText: "Date of Birth (Must be 16 or older)",
              hintStyle: const TextStyle(color: AppColors.textSecondary),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.blue),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.textSecondary.withOpacity(0.4)),
                borderRadius: BorderRadius.circular(8),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Colors.red),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Colors.red, width: 2.0),
              ),
              suffixIcon: const Icon(Icons.calendar_today, color: AppColors.textSecondary),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ),
      ),
    );
  }

  Widget genderRadioButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Gender", style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: RadioListTile<String>(
                  title: const Text("Male"),
                  value: "Male",
                  groupValue: selectedGender,
                  onChanged: (value) => setState(() => selectedGender = value),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              Expanded(
                child: RadioListTile<String>(
                  title: const Text("Female"),
                  value: "Female",
                  groupValue: selectedGender,
                  onChanged: (value) => setState(() => selectedGender = value),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              Expanded(
                child: RadioListTile<String>(
                  title: const Text("Other"),
                  value: "Other",
                  groupValue: selectedGender,
                  onChanged: (value) => setState(() => selectedGender = value),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
          if (selectedGender == null && _formKey.currentState?.validate() == false) 
            const Padding(
              padding: EdgeInsets.only(left: 16.0, top: 4),
              child: Text(
                "Required",
                style: TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

  Widget locationField() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: GestureDetector(
        onTap: _getCurrentLocation,
        child: AbsorbPointer(
          child: TextFormField(
            controller: locationController, 
            validator: (val) => selectedLocation == null || selectedLocation!.isEmpty ? 'Required' : null,
            decoration: InputDecoration(
              hintText: selectedLocation == null ? "Select your location" : selectedLocation,
              hintStyle: const TextStyle(color: AppColors.textSecondary),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.blue),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.textSecondary.withOpacity(0.4)),
                borderRadius: BorderRadius.circular(8),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Colors.red),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Colors.red, width: 2.0),
              ),
              suffixIcon: const Icon(Icons.location_on, color: AppColors.textSecondary),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ),
      ),
    );
  }

  Widget educationDropdown() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButtonFormField<String>(
            value: selectedEducation,
            validator: (val) => val == null || val.isEmpty ? 'Required' : null,
            decoration: InputDecoration(
              hintText: "Education",
              hintStyle: const TextStyle(color: AppColors.textSecondary),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AppColors.textSecondary.withOpacity(0.4)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.blue),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Colors.red),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Colors.red, width: 2.0),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            items: educationOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (value) => setState(() {
              selectedEducation = value;
              if (value != 'Other') {
                otherEducationController.clear();
              }
            }),
          ),
        ],
      ),
    );
  }

  Widget interestChips() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Interests", style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...interestOptions.map((interest) => FilterChip(
                    label: Text(interest),
                    selected: selectedInterests.contains(interest),
                    onSelected: (selected) {
                      if (selected) {
                        addInterest(interest);
                      } else {
                        removeInterest(interest);
                      }
                    },
                  )),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: "Add custom interest",
                    hintStyle: const TextStyle(color: AppColors.textSecondary),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: AppColors.textSecondary.withOpacity(0.4)),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () {
                        addInterest(interestController.text.trim()); 
                        interestController.clear();
                      },
                    ),
                  ),
                  controller: interestController,
                  onSubmitted: (value) {
                    addInterest(value.trim()); 
                    interestController.clear();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: selectedInterests.map((interest) => Chip(
                  label: Text(interest),
                  onDeleted: () => removeInterest(interest),
                )).toList(),
          ),
        ],
      ),
    );
  }

  Widget termsCheckbox() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Checkbox(
            value: termsAccepted,
            onChanged: (value) => setState(() => termsAccepted = value ?? false),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => termsAccepted = !termsAccepted),
              child: const Text(
                "I agree to the Terms and Conditions",
                style: TextStyle(color: AppColors.textPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
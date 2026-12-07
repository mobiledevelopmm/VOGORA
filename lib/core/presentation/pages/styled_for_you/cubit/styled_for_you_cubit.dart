import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:untitled/core/data/datasources/services/outfit_service.dart';
import 'package:untitled/core/data/models/outfit_item_model.dart';

part 'styled_for_you_state.dart';
part 'styled_for_you_cubit.freezed.dart';

class StyledForYouCubit extends Cubit<StyledForYouState> {
  final OutfitService _outfitService;
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  StreamSubscription<List<OutfitItem>>? _outfitsSubscription;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
  _savedSubscription;

  static const List<String> categories = [
    'All',
    'Casual',
    'Formal',
    'Korean',
    'Streetwear',
    'Sporty',
  ];

  StyledForYouCubit({
    required OutfitService outfitService,
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _outfitService = outfitService,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance,
        super(const StyledForYouState());

  CollectionReference<Map<String, dynamic>>? get _savedCollection {
    final uid = _auth.currentUser?.uid;

    if (uid == null) return null;

    return _firestore
        .collection('users')
        .doc(uid)
        .collection('saved_outfits');
  }

  DocumentReference<Map<String, dynamic>> _savedDocument(
      OutfitItem outfit,
      ) {
    return _savedCollection!.doc('styled_for_you_${outfit.id}');
  }

  void loadOutfits(String gender) {
    emit(state.copyWith(
      isLoading: true,
      errorMessage: null,
    ));

    _outfitsSubscription?.cancel();

    _outfitsSubscription = _outfitService
        .getOutfits(
      gender: gender,
      type: 'styled_for_you',
    )
        .listen(
          (outfits) {
        emit(state.copyWith(
          outfits: outfits,
          isLoading: false,
          errorMessage: null,
        ));
      },
      onError: (error) {
        emit(state.copyWith(
          isLoading: false,
          errorMessage: error.toString(),
        ));
      },
    );

    _listenToSavedOutfits();
  }

  void _listenToSavedOutfits() {
    final collection = _savedCollection;

    if (collection == null) {
      emit(state.copyWith(savedOutfitIds: {}));
      return;
    }

    _savedSubscription?.cancel();

    _savedSubscription = collection.snapshots().listen(
          (snapshot) {
        final savedIds = snapshot.docs
            .where((doc) =>
            doc.id.startsWith('styled_for_you_'))
            .map((doc) => doc.id.substring(
          'styled_for_you_'.length,
        ))
            .toSet();

        emit(state.copyWith(savedOutfitIds: savedIds));
      },
      onError: (error) {
        emit(state.copyWith(
          errorMessage: 'Unable to load saved outfits.',
        ));
      },
    );
  }

  void selectCategory(String category) {
    if (!categories.contains(category)) return;

    emit(state.copyWith(selectedCategory: category));
  }

  List<OutfitItem> get filteredOutfits {
    if (state.selectedCategory == 'All') {
      return state.outfits;
    }

    return state.outfits.where((outfit) {
      return outfit.category.trim().toLowerCase() ==
          state.selectedCategory.trim().toLowerCase();
    }).toList();
  }

  bool isSaved(OutfitItem outfit) {
    return state.savedOutfitIds.contains(outfit.id);
  }

  Future<void> toggleSaved(OutfitItem outfit) async {
    final collection = _savedCollection;

    if (collection == null) {
      emit(state.copyWith(
        message: 'Please login to save outfits.',
      ));
      return;
    }

    try {
      final docRef = _savedDocument(outfit);
      final doc = await docRef.get();

      if (doc.exists) {
        await docRef.delete();

        emit(state.copyWith(
          message: 'Removed from Saved',
        ));
      } else {
        await docRef.set({
          'id': outfit.id,
          'title': outfit.title,
          'description': outfit.description,
          'category': outfit.category,
          'gender': outfit.gender,
          'type': outfit.type,
          'imageURL': outfit.imageURL,
          'source': 'styled_for_you',
          'savedAt': FieldValue.serverTimestamp(),
        });

        emit(state.copyWith(
          message: 'Added to Saved ❤️',
        ));
      }
    } catch (error) {
      emit(state.copyWith(
        message: 'Could not save outfit: $error',
      ));
    }
  }

  void clearMessage() {
    emit(state.copyWith(message: null));
  }

  @override
  Future<void> close() async {
    await _outfitsSubscription?.cancel();
    await _savedSubscription?.cancel();
    return super.close();
  }
}
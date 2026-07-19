class StaticFile {
  static String myLocation = 'Paris';
  static int myLocationIndex = 0;

  static void updateLocation(String location) {
    myLocation = location;
    myLocationIndex = 0;
  }
}

class CircularList<T> {
  final List<T> _items;
  int _currentIndex = 0;

  int get size => _items.length;

  CircularList(this._items);

  T? next() {
    if (_items.isEmpty) {
      return null;
    }
    T item = _items[_currentIndex];
    _currentIndex = (_currentIndex + 1) % _items.length;
    return item;
  }
}

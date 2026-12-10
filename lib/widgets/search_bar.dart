import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class DaisySearchBar extends StatefulWidget {
  const DaisySearchBar({
    super.key,
    required this.onSearch,
    required this.firstDay,
    required this.lastDay,
  });

  final void Function(String location, DateTime? date, String query) onSearch;
  final DateTime firstDay;
  final DateTime lastDay;

  @override
  State<DaisySearchBar> createState() => _DaisySearchBarState();
}

class _DaisySearchBarState extends State<DaisySearchBar> {
  final _location = TextEditingController();
  final _query = TextEditingController();
  DateTime? _selectedDate;

  @override
  void dispose() {
    _location.dispose();
    _query.dispose();
    super.dispose();
  }

  void _submit() {
    widget.onSearch(_location.text, _selectedDate, _query.text);
  }

  void _clear() {
    _location.clear();
    _query.clear();
    setState(() => _selectedDate = null);
    _submit();
  }

  Future<void> _pickDate() async {
    final selectedDate = _selectedDate;
    final isInRange =
        selectedDate != null &&
        !selectedDate.isBefore(widget.firstDay) &&
        !selectedDate.isAfter(widget.lastDay);
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: isInRange ? selectedDate : DateTime.now(),
      firstDate: widget.firstDay,
      lastDate: widget.lastDay,
    );

    if (pickedDate != null && mounted) {
      setState(() => _selectedDate = pickedDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    final date = _selectedDate;
    final fields = [
      TextField(
        controller: _location,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => _submit(),
        decoration: const InputDecoration(
          prefixIcon: Icon(
            Icons.location_on_outlined,
            color: AppColors.primary,
          ),
          labelText: 'LOCATION',
          hintText: 'City or Zip Code',
          border: InputBorder.none,
        ),
      ),
      Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  prefixIcon: Icon(
                    Icons.calendar_month_outlined,
                    color: AppColors.primary,
                  ),
                  labelText: 'DATES',
                  border: InputBorder.none,
                ),
                child: Text(
                  date == null
                      ? 'All Dates'
                      : MaterialLocalizations.of(context)
                            .formatCompactDate(date),
                ),
              ),
            ),
          ),
          if (date != null)
            IconButton(
              onPressed: () {
                setState(() => _selectedDate = null);
                _submit();
              },
              icon: const Icon(Icons.close),
              tooltip: 'Clear date',
            ),
        ],
      ),
      TextField(
        controller: _query,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => _submit(),
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.search, color: AppColors.primary),
          labelText: 'SEARCH',
          hintText: 'Artist, Event or Venue',
          border: InputBorder.none,
        ),
      ),
    ];
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextButton(onPressed: _clear, child: const Text('Clear')),
        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 22),
          ),
          child: const Text('Search'),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 800;
        return Container(
          color: AppColors.background,
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 16 : 40,
            vertical: 30,
          ),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primary),
            ),
            child: compact
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ...fields,
                      Align(alignment: Alignment.centerRight, child: actions),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(flex: 2, child: fields[0]),
                      Expanded(flex: 2, child: fields[1]),
                      Expanded(flex: 3, child: fields[2]),
                      actions,
                    ],
                  ),
          ),
        );
      },
    );
  }
}

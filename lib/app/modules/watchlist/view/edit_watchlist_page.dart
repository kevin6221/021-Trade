import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../view_model/watchlist_bloc.dart';
import '../../../core/models/stock.dart';
import '../../../utils/extensions/context_extensions.dart';

class EditWatchlistPage extends StatefulWidget {
  const EditWatchlistPage({super.key});

  @override
  State<EditWatchlistPage> createState() => _EditWatchlistPageState();
}

class _EditWatchlistPageState extends State<EditWatchlistPage> {
  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    final state = context.read<WatchlistBloc>().state;
    final name = (state is WatchlistLoaded)
        ? state.currentWatchlistName
        : 'Watchlist 1';
    final numberPart = name.replaceFirst('Watchlist ', '');
    _nameController = TextEditingController(text: numberPart);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: BlocBuilder<WatchlistBloc, WatchlistState>(
          builder: (context, state) {
            final name = (state is WatchlistLoaded)
                ? state.currentWatchlistName
                : 'Watchlist 1';
            return Text('${context.tr('edit')} $name');
          },
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF9F9F9),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFEEEEEE)),
              ),
              child: TextFormField(
                controller: _nameController,
                textAlign: TextAlign.start,
                textAlignVertical: TextAlignVertical.center,
                textInputAction: TextInputAction.done,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(3),
                ],
                style: const TextStyle(fontSize: 18, color: Colors.black),
                onChanged: (value) {
                  context.read<WatchlistBloc>().add(
                    UpdateWatchlistName(newName: 'Watchlist $value'),
                  );
                },
                decoration: const InputDecoration(
                  prefixText: 'Watchlist ',
                  prefixStyle: TextStyle(fontSize: 18, color: Colors.black),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 10),
                  suffixIcon: Icon(Icons.edit, size: 18, color: Colors.grey),
                ),
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<WatchlistBloc, WatchlistState>(
              builder: (context, state) {
                if (state is WatchlistLoaded) {
                  return ReorderableListView.builder(
                    itemCount: state.stocks.length,
                    onReorder: (oldIndex, newIndex) {
                      context.read<WatchlistBloc>().add(
                        ReorderStock(oldIndex: oldIndex, newIndex: newIndex),
                      );
                    },
                    itemBuilder: (context, index) =>
                        _buildListItem(state.stocks[index], index),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.black),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Edit other watchlist',
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      context.tr('save_watchlist'),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListItem(Stock stock, int index) {
    return Container(
      key: ValueKey(stock.id),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE), width: 1)),
      ),
      child: Row(
        children: [
          const Icon(Icons.menu, color: Colors.black, size: 20),
          const SizedBox(width: 16),
          Text(
            stock.symbol,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black54,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.black),
            onPressed: () {
              context.read<WatchlistBloc>().add(RemoveStock(stockId: stock.id));
            },
          ),
        ],
      ),
    );
  }
}

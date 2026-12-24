#include <mitsuba/render/util.h>

MTS_NAMESPACE_BEGIN

class MyUtility : public Utility {
public:
	int run(int argc, char **argv) {
		cout << "Hello world!" << endl;
		return 0;
	}

	MTS_DECLARE_CLASS()
};

MTS_EXPORT_UTILITY(MyUtility, "Example utility")
MTS_NAMESPACE_END

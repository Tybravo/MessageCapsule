import { Box, Container, Flex, Heading, Tabs } from "@radix-ui/themes";
import CustomConnectButton from "./CustomConnectButton";
import CreateCapsule from "./CreateCapsule";
import ViewCapsules from "./ViewCapsules";

function App() {
  return (
    <>
      <Flex
        position="sticky"
        px="4"
        py="3"
        justify="between"
        align="center"
        style={{
          borderBottom: "1px solid var(--gray-a4)",
          background: "rgba(255, 255, 255, 0.95)",
          backdropFilter: "blur(10px)",
          zIndex: 1000
        }}
      >
        <Flex align="center" gap="3">
          <Box
            style={{
              width: "40px",
              height: "40px",
              background: "linear-gradient(135deg, #667eea 0%, #764ba2 100%)",
              borderRadius: "10px",
              display: "flex",
              alignItems: "center",
              justifyContent: "center",
              color: "white",
              fontWeight: "bold",
              fontSize: "20px"
            }}
          >
            💌
          </Box>
          <Heading size="6" style={{ color: "var(--gray-12)" }}>
            Secret Capsules
          </Heading>
        </Flex>

        <Box>
          <CustomConnectButton />
        </Box>
      </Flex>
      
      <Container size="3" py="5">
        <Tabs.Root defaultValue="create" style={{ width: "100%" }}>
          <Tabs.List>
            <Tabs.Trigger value="create" style={{ padding: "12px 20px", fontWeight: "600" }}>
              ✨ Create Capsule
            </Tabs.Trigger>
            <Tabs.Trigger value="view" style={{ padding: "12px 20px", fontWeight: "600" }}>
              📨 View Capsules
            </Tabs.Trigger>
          </Tabs.List>

          <Box pt="4">
            <Tabs.Content value="create">
              <CreateCapsule />
            </Tabs.Content>
            
            <Tabs.Content value="view">
              <ViewCapsules />
            </Tabs.Content>
          </Box>
        </Tabs.Root>
      </Container>
    </>
  );
}

export default App;
